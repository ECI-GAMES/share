---
layout: default
title: 案例 3：静态文件与接口反向代理
permalink: /cases/03-reverse-proxy/
parent: Nginx 分享案例目录
nav_order: 3
---

# 案例 3：静态文件与接口反向代理

## 目标

在同一个域名下保留静态页面，同时把 `/api/` 开头的请求转发到后端服务。假设后端监听 `127.0.0.1:3000`。

## 完整配置

```nginx
events {
    worker_connections 1024;
}

http {
    default_type application/octet-stream;

    types {
        text/html html;
        text/css css;
        application/javascript js;
        application/json json;
    }

    server {
        listen 8080;
        server_name _;
        root /srv/demo/site;

        # /api/users -> http://127.0.0.1:3000/users
        # proxy_pass 末尾的 / 会替换掉匹配到的 /api/。
        location /api/ {
            proxy_http_version 1.1;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;

            proxy_connect_timeout 3s;
            proxy_send_timeout 10s;
            proxy_read_timeout 10s;

            proxy_pass http://127.0.0.1:3000/;
        }

        location / {
            try_files $uri $uri/ /index.html;
        }
    }
}
```

## 讲解重点

- `/api/` 是网关和静态页面之间的边界。
- `proxy_pass http://127.0.0.1:3000/;` 的 URI 部分决定路径替换行为。
- `X-Forwarded-*` 让后端知道原始客户端和原始协议。
- Nginx 可以正常启动；访问 `/api/` 时才要求 `127.0.0.1:3000` 有服务监听。
