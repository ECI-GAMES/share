---
layout: default
title: 接口反向代理
permalink: /cases/reverse-proxy/
nav_order: 3
---

# 接口反向代理

## 目标

在同一个域名下将部分请求转发到其它服务

## 完整配置

```nginx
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
        proxy_connect_timeout 3s;
        proxy_send_timeout 10s;
        proxy_read_timeout 10s;

        proxy_pass http://127.0.0.1:3000;

        # 访问 /api/user/1 -> 转发到 http://127.0.0.1:3000/api/user/1
    }
    
    location /api/ {
        proxy_pass http://127.0.0.1:3000/;
        # proxy_pass 末尾的 / 表示指定请求路径，此时 nginx 会忽略 url 中关于 location 的规则
        # 访问 /api/user/1 -> 转发到 http://127.0.0.1:3000/user/1
    }

    location ~ ^/api/(.+)$ {
        proxy_pass http://127.0.0.1:3000;

        # 访问 /api/user/1 -> 转发到 http://127.0.0.1:3000/api/user/1
        # 正则模式下不能对转发地址配置路径, 比如在末尾设置 `/`
    }

    location ~ ^/api/(.+)$ {
        rewrite ^/api/(.*)$ /$1 break;
        # 如果需要删除 api 关键字, 通过重写 url 地址来修正转发地址

        proxy_pass http://127.0.0.1:3000;
    }

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

## 技巧

- proxy_pass 末尾有 `/` 则不会携带 `location` 中的规则
- 通过正则方式规则匹配路由时，转发地址不能配置路径, 包括只在末尾设置 `/` 
