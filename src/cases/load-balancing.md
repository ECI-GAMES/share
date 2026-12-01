---
layout: default
title: 负载均衡与故障转移
permalink: /cases/load-balancing/
nav_order: 7
---

# 负载均衡与故障转移

## 配置

```nginx
upstream server_backend {
    # 分配75%的流量，如果在 10秒内发生3次错误，则该节点停用10秒
    server 127.0.0.1:3001 weight=3 max_fails=3 fail_timeout=10s; 
    server 127.0.0.1:3002 weight=1 max_fails=3 fail_timeout=10s;

    # 备用节点，如果主节点都发生异常时，启用该节点
    server 127.0.0.1:3003 backup;

    # 下面两种模式对请求按一定规则处理
    # least_conn;
    # ip_hash;
}

server {
    listen 8080;
    server_name _;

    proxy_http_version 1.1;
    proxy_set_header Connection "";
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;

    location /api/ {
        proxy_pass http://server_backend/;
    }
}
```

## 技巧

- `weight`：按权重分配流量。
- `least_conn`：优先选择当前连接数少的节点。
- `ip_hash`：尽量让同一个客户端落到同一节点。
- `round-robin`：默认模式，选择默认模式无需刻意启用，nginx 默认规则。
- `backup`：主节点不可用时才接收流量。

