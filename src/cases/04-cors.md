---
layout: default
title: 案例 4：反向代理处理 AJAX CORS
permalink: /cases/04-cors/
parent: Nginx 分享案例目录
nav_order: 4
---

# 案例 4：反向代理处理 AJAX CORS

## 目标

在案例 3 的 `/api/` 代理上增加 CORS。示例只允许本地开发前端来源；生产环境应替换为明确的域名白名单。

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

    # 只反射白名单来源，不直接把任意 Origin 原样返回。
    map $http_origin $cors_origin {
        default "";
        ~^https?://localhost(:[0-9]+)?$ $http_origin;
        ~^https?://127\.0\.0\.1(:[0-9]+)?$ $http_origin;
    }

    server {
        listen 8080;
        server_name _;
        root /srv/demo/site;

        location /api/ {
            add_header Access-Control-Allow-Origin $cors_origin always;
            add_header Access-Control-Allow-Credentials "true" always;
            add_header Access-Control-Allow-Methods "GET, POST, PUT, PATCH, DELETE, OPTIONS" always;
            add_header Access-Control-Allow-Headers "Content-Type, Authorization, X-Requested-With" always;
            add_header Access-Control-Max-Age 600 always;
            add_header Vary "Origin" always;

            # 浏览器的预检请求不需要访问后端。
            if ($request_method = OPTIONS) {
                return 204;
            }

            proxy_http_version 1.1;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            proxy_pass http://127.0.0.1:3000/;
        }

        location / {
            try_files $uri $uri/ /index.html;
        }
    }
}
```

## 讲解重点

- AJAX 跨域通常先发送 `OPTIONS` 预检请求。
- `Access-Control-Allow-Credentials: true` 不能搭配 `*`，所以配置返回经过白名单校验的 Origin。
- CORS 只解决浏览器访问权限，不解决后端认证和业务授权。
