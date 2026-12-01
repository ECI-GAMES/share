---
layout: default
title: location 模式与匹配优先级
permalink: /cases/location-priority/
nav_order: 6
---

# `location` 模式与匹配优先级

location 常见的几种配置方式

## 配置

```nginx
server {
    listen 8080;
    server_name _;
    root /data/demo/site;

    # 1. 精确匹配：只匹配 /health。
    location = /health {
        return 200 "health: ok\n";
    }

    # 2. ^~ 前缀：如果请求地址与该规则匹配上，则不在检测其它 location 规则
    location ^~ /assets/ {
        alias /data/demo/assets/;
    }

    # 3. 正则匹配
    location ~* \.(?:css|js)$ {
        expires 1h;
        try_files $uri =404;
    }

    # 4. 匹配 /api/ 开头的请求地址
    location /api/ {
        return 200 '{"route":"api-prefix"}\n';
    }

    # 5. 兜底：常用于 SPA 服务
    location / {
        try_files $uri $uri/ /index.html;
    }

    # 命名规则，常用于 nginx 内部请求
    location @image {
        proxy_pass http://127.0.0.1:3000;
        # 在命名规则的逻辑中 proxy_pass 的要求与正则模式相同
    }

    location /images/ {
        # 先在本地尝试获取 $url 对应的文件，如果不存在在将请求转发到 @image
        try_files $uri @image;
    }
}
```

## 匹配顺序

1. 先检查精确匹配 `=`。
2. 在匹配 `^~` 关键字，如果该规则有命中的则停止。
3. 在匹配正则模式 `~` / `~*`，按 location 的先后顺序进行匹配, 命中后也会停止。
4. 最后为普通的前缀匹配，规则为匹配长度最大的优先级最高, 比如 `/api/` 的优先级大于 `/`。

## 技巧

- `~` 正则匹配规则的关键字
- `~*` 不区分大小写
- `@` 命名规则只在 server 空间内使用，不对外提供服务，类似于私有方法
