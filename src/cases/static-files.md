---
layout: default
title: 静态文件服务
permalink: /cases/static-files/
nav_order: 2
---

# 静态文件服务

## 目标

理解 `root`、`alias` 和 `try_files` 三者的区别。

## 完整配置

```nginx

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
```

## `alias` 案例一：把 URL 映射到单个文件

如果一个 URL 只对应一个文件，可以使用精确匹配，并让 `alias` 直接指向文件：

```nginx
location = /download/latest.conf {
    alias /srv/demo/releases/nginx.conf;
}
```

访问 `/download/latest.conf` 时，Nginx 读取的是 `/srv/demo/releases/nginx.conf`。这里的 `alias` 指向文件，因此路径末尾不需要 `/`；`location =` 也能避免其他 URL 意外匹配到这个文件。

## `alias` 案例二：在正则 location 中使用捕获组

正则 location 不能像普通前缀 location 那样直接拼接路径，需要在正则中捕获文件名，并在 `alias` 中引用捕获组：

```nginx
location ~ ^/images/([A-Za-z0-9_-]+\.(?:png|jpe?g|gif))$ {
    alias /srv/demo/images/$1;
}
```

访问 `/images/logo.png` 时，`$1` 的值为 `logo.png`，最终读取 `/srv/demo/images/logo.png`。如果正则中没有捕获组，或 `alias` 没有引用捕获结果，映射就不会得到预期路径。

## 重点

- `root` 保留完整 URI，再拼接到根目录；对于前缀 location，`/assets/app.js` 会映射到 `/srv/demo/site/assets/app.js`。
- 在普通前缀 location 中，`alias` 用指定路径替换匹配到的 location 前缀；因此 `/assets/app.js` 会映射到 `/srv/demo/assets/app.js`，而不是再追加完整的 `/assets/app.js`。
- `try_files` 会按顺序检查 `$uri`、`$uri/`，最后把请求内部转到 `/index.html`。
- 目录映射时，`location /assets/` 和 `alias /srv/demo/assets/` 通常应成对保留结尾 `/`；如果 `alias` 映射的是单个文件（如上面的精确匹配），则不应添加 `/`。
- 在正则 location 中，`alias` 应引用正则捕获组，例如 `$1`；这是正则映射与普通前缀映射的重要区别。


