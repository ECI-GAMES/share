---
layout: default
title: 案例 7：负载均衡与故障转移
permalink: /cases/07-load-balancing/
parent: Nginx 分享案例目录
nav_order: 7
---

# 案例 7：负载均衡与故障转移

## 目标

用一个完整配置展示最常见的 upstream 配置：默认轮询、权重、失败参数和备用节点。

## 完整配置

```nginx
events {
    worker_connections 1024;
}

http {
    default_type application/octet-stream;

    types {
        application/json json;
        text/plain txt;
    }

    upstream demo_backend {
        # 默认是 round-robin：按顺序把请求分给可用节点。
        server 127.0.0.1:3001 weight=3 max_fails=3 fail_timeout=10s;
        server 127.0.0.1:3002 weight=1 max_fails=3 fail_timeout=10s;

        # 主节点都不可用时才使用 backup 节点。
        server 127.0.0.1:3003 backup;

        keepalive 32;

        # 下面两种模式是替代方案，实际使用时只能选择一种：
        # least_conn;
        # ip_hash;
    }

    server {
        listen 8080;
        server_name _;

        location /api/ {
            proxy_http_version 1.1;
            proxy_set_header Connection "";
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;

            proxy_next_upstream error timeout http_502 http_503 http_504;
            proxy_pass http://demo_backend/;
        }

        location = /health {
            default_type text/plain;
            return 200 "gateway: ok\n";
        }
    }
}
```

## 常用模式

- **round-robin**：默认模式，适合请求耗时较均匀的服务。
- **weight**：按权重分配流量，适合机器规格不同的节点。
- **least_conn**：优先选择当前连接数少的节点，适合请求耗时差异明显的服务。
- **ip_hash**：尽量让同一个客户端落到同一节点，适合需要简单会话黏性的旧系统。
- **backup**：主节点不可用时才接收流量。

重试只适合幂等请求；对已经产生副作用的写请求，不能只靠 `proxy_next_upstream` 保证安全。
