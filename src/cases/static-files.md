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

    index index.html;
    root /data/demo/site;

    location /assets/ {
        alias /data/demo/assets/;
        # alias：用指定目录替换整个 location 前缀
        # 访问 /assets/app.js -> 返回 /data/demo/assets/app.js
    }

    # 适合 SPA 的前端项目
    location / {
        # try_files：按顺序检查文件或目录，找不到时回退到 index.html
        try_files $uri $uri/ /index.html;
    }
}
```

## `alias` 案例1：把 URL 映射到单个文件

精确匹配，可以将 `alias` 直接指向目标文件

```nginx
location = /download/template.xlsx {
    alias /data/demo/releases/template.xlsx;
}
```

访问 `/download/template.xlsx` 时，Nginx 读取的是 `/data/demo/releases/template.xlsx`

## `alias` 案例2：在正则中使用

通过正则 `捕获组` 原理，获取 location 中的数据

```nginx
location ~ ^/images/([A-Za-z0-9_-]+\.(?:png|jpe?g|gif))$ {
    alias /data/demo/images/$1;
}
```

访问 `/images/logo.png` 时，`$1` 的值为 `logo.png`，最终读取 `/data/demo/images/logo.png`

## 重点

- `root` 保留完整 URI，再拼接到根目录
- `try_files` 会按顺序检查 `$uri`、`$uri/`，最后把请求内部转到 `/index.html`
- 将 location 匹配的 URI 部分替换为 `alias` 指定的目录


### 技巧

```nginx

server {
    listen 8080;
    server_name _;

    location /assets/ {
        alias /data/demo/assets/;
    }
}
```

访问 /assets/app.js 匹配 location 的 `/assets/`<br>
获取 URL 中剩余的 `app.js`<br>
与 `alias` 路径进行拼接, 得到 /data/demo/assets/app.js<br>