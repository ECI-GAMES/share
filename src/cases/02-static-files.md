---
layout: default
title: 案例 2：静态文件服务
permalink: /cases/02-static-files/
parent: Nginx 分享案例目录
nav_order: 2
---

# 案例 2：静态文件服务

## 目标

用一个完整配置区分 `root`、`alias` 和 `try_files`。保存为 `nginx.conf` 后，可以直接用于 Nginx 或 `nginx:alpine` 容器。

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
        image/svg+xml svg;
        image/png png;
        image/jpeg jpg jpeg;
    }

    sendfile on;

    server {
        listen 8080;
        server_name _;

        # root：把 URI 拼接到目录后面。
        # /index.html -> /srv/demo/site/index.html
        root /srv/demo/site;

        # alias：用指定目录替换整个 location 前缀。
        # /assets/app.js -> /srv/demo/assets/app.js
        location /assets/ {
            alias /srv/demo/assets/;
        }

        # try_files：按顺序检查文件或目录，找不到时回退到 index.html。
        # 适合 SPA 的前端路由刷新。
        location / {
            try_files $uri $uri/ /index.html;
        }
    }
}
```

## 讲解重点

- `root` 保留完整 URI，再拼接到根目录；`alias` 替换匹配到的 URI 前缀。
- `try_files` 会按顺序检查 `$uri`、`$uri/`，最后把请求内部转到 `/index.html`。
- `alias` 目录通常要注意结尾 `/`；本例中 `/assets/` 和 `/srv/demo/assets/` 成对出现。

## 运行准备

```bash
mkdir -p /srv/demo/site /srv/demo/assets
echo '<h1>static page</h1>' > /srv/demo/site/index.html
echo 'console.log("asset")' > /srv/demo/assets/app.js
nginx -t -c "$PWD/nginx.conf"
nginx -c "$PWD/nginx.conf" -g 'daemon off;'
```

验证：访问 `/`、`/any/frontend/route`、`/assets/app.js`。
