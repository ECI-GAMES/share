---
layout: default
title: 题外篇：Nginx 实用配置指南
permalink: /extras/nginx-configuration-tips/
nav_order: 10
---


## 启用 gzip

gzip 会对请求响应的内容进行压缩，适合 HTML、CSS、JavaScript、JSON、XML 和 SVG 等文本内容。

```nginx
http {
    include       mime.types;
    default_type  application/octet-stream;

    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_comp_level 5;

    gzip_types text/plain text/css application/json application/javascript application/xml image/svg+xml;
}
```

几个需要注意的点：

- `gzip_comp_level` 越高越消耗 CPU，通常使用 `4` 到 `6` 即可，不必盲目设为 `9`。
- `gzip_vary on` 会增加头信息 `Vary: Accept-Encoding`，便于区分压缩和未压缩响应。
- 音视频, 图像等文件不用压缩, 这类文件大多情况下都是已经压缩过的，通常这类文件体积比较大，对这类文件进行压缩浪费 CPU 资源并延迟了服务的响应。

可以使用下面的命令验证响应是否启用了 gzip：

```bash
curl -I -H 'Accept-Encoding: gzip' http://127.0.0.1:8080/index.html
```

响应头中出现 `Content-Encoding: gzip` 表示配置已经生效。

## 手动预压缩文件并启用 `gzip_static`

gzip 会占用请求处理时的 CPU。对于部署后不再变化的静态资源，可以提前生成 `.gz` 文件，让 Nginx 直接返回压缩结果。

在原件旁生成同名的 `.gz` 文件。

目录结构如下：

```text
/data/demo/site/assets/app.js
/data/demo/site/assets/app.css
```
压缩后
```text
/data/demo/site/assets/app.js
/data/demo/site/assets/app.js.gz
/data/demo/site/assets/app.css
/data/demo/site/assets/app.css.gz
```


同时压缩 js 与 css 文件
```bash
gzip -k -9 ./*.js ./*.css
```

Nginx 配置如下：

```nginx
server {
    listen 8080;
    server_name _;
    root /data/demo/site;

    gzip on;
    gzip_vary on;
    gzip_types text/css application/javascript application/json image/svg+xml;

    location /assets/ {
        gzip_static on;  # 会先检查 gz 文件是否存在，对于没有 gz 缓存文件的请求会增加一次判断的消耗
        try_files $uri =404; # 判断文件是否存在, 存在则返回, 不存在则跳转到 404
    }
}
```

当客户端发请求 `/assets/app.js` 时，Nginx 会优先查找并返回 `app.js.gz`。<br/>
如果客户端不支持 gzip 仍会收到原始的 `app.js`。<br/>
如果 `.gz` 文件不存在，开启了 `gzip on` 时仍会执行动态压缩。


## 修改配置后先验证语法，再重启

使用 reload 命令时 nginx 会先创建新的 worker, 新的请求使用新的 worker 处理, 进行中为关闭的旧请求还是会在之前的 worker 中进行处理，通过该方式来实现平滑重启的效果。

```bash
nginx -t
nginx -s reload
```

## 使用 `map` 生成变量，减少复杂的 `if`


```nginx
map $http_user_agent $block_ua {
    default 0;
    "~*Thunder" 1;
    "~*Xunlei" 1;
    "~*XL" 1;
    "~*FlashGet" 1;
    "~*IDM" 1; # Internet Download Manager
    "~*Internet.Download.Manager" 1; # 某些版本的完整 UA
    "~*WinHTTP" 1;
    "~*HttpClient" 1;
    "~*wget" 1;
    "~*curl" 1;
    "~*python" 1;
    "~*java" 1;
    "~*scrapy" 1;
    "~*spider" 1;
}

server {
    listen 80;
    server_name _;

    # 判断请求头，如果在黑名单中则直接停止服务
    if ($block_ua = 1) {
        return 403;
    }

    location / {
        root /data/demo/site;
        try_files $uri $uri/ /index.html;
    }
}
```

## 只给带指纹的静态资源设置长期缓存

文件名包含哈希时，例如 `app.a1b2c3.js`，适合设置长期缓存。

```nginx
location ~* \.(?:css|js|png|jpe?g|gif|svg|webp|ico|woff2?)$ {
    try_files $uri =404;
    add_header Cache-Control "public, max-age=2592000, immutable";
    access_log off;
}
```

- `public` 告诉下游保存该请求
- `max-age` 缓存时间, 此处为缓存30天
- `immutable` 表示该资源在有效期内都不会发生变化



## 使用 `include` 复用公共代理配置

常用的配置，可以提取到单独文件。<br/>
公共配置集中维护后，可以减少不同服务之间的行为差异。

# /data/snippets/proxy-common.conf

```nginx
proxy_http_version 1.1;
proxy_set_header Host $host;
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
```

在代理位置中复用：

```nginx
location /api/ {
    include /data/snippets/proxy-common.conf;
    proxy_pass http://127.0.0.1:3000;
}
```