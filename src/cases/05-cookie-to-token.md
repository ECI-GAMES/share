---
layout: default
title: 案例 5：Cookie 转换为 Token 请求头
permalink: /cases/05-cookie-to-token/
parent: Nginx 分享案例目录
nav_order: 5
---

# 案例 5：Cookie 转换为 Token 请求头

## 目标

假设浏览器携带名为 `session_id` 的 Cookie，而后端需要 `X-Token` 或 `Authorization` 请求头。Nginx 可以在反向代理时完成这个转换，不需要修改 AJAX 请求体。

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

    # Nginx 会把 Cookie: session_id=abc123 暴露为 $cookie_session_id。
    map $cookie_session_id $request_token {
        default $cookie_session_id;
        "" "";
    }

    map $cookie_session_id $authorization_header {
        default "Bearer $cookie_session_id";
        "" "";
    }

    server {
        listen 8080;
        server_name _;
        root /srv/demo/site;

        location /api/ {
            proxy_http_version 1.1;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;

            # Cookie 内容转换为后端请求头。
            proxy_set_header X-Token $request_token;
            proxy_set_header Authorization $authorization_header;

            proxy_pass http://127.0.0.1:3000/;
        }

        location / {
            try_files $uri $uri/ /index.html;
        }
    }
}
```

## 讲解重点

- `$cookie_session_id` 是 Nginx 读取 Cookie 的内置变量。
- 这里转换的是**上游请求头字段**，不是把 JSON 请求体改成 `token` 字段。
- 如果后端必须接收 JSON 的 `token` 字段，应由后端或专门的请求转换服务处理，不建议在 Nginx 中重写任意请求体。
