---
layout: default
title: 反向代理处理 AJAX CORS
permalink: /cases/cors/
nav_order: 4
---

# 反向代理处理 AJAX CORS

在 Nginx 中提前处理跨域，提高请求的响应效率


## 配置

```nginx
# 只反射白名单来源，不直接把任意 Origin 原样返回。
map $http_origin $cors_origin {
    default "";
    ~^https?://localhost(:[0-9]+)?$ $http_origin;
    ~^https?://127\.0\.0\.1(:[0-9]+)?$ $http_origin;
}

server {
    listen 8080;
    server_name _;
    root /data/demo/site;

    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;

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

        
        proxy_pass http://127.0.0.1:3000/;
    }

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

## 技巧

- AJAX 跨域通常先发送 `OPTIONS` 预检请求。
- `Access-Control-Allow-Credentials: true` 不能搭配 `*`，所以配置返回经过白名单校验的 Origin。


## 隐藏头信息

如果 proxy_pass 返回的头信息中与自定义的头信息重复

```nginx
proxy_hide_header Access-Control-Allow-Origin;
proxy_hide_header Access-Control-Allow-Credentials;
proxy_hide_header Access-Control-Allow-Methods;
proxy_hide_header Access-Control-Allow-Headers;
proxy_hide_header Access-Control-Max-Age;
```