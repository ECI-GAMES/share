---
layout: default
title: 案例 6：location 模式与匹配优先级
permalink: /cases/06-location-priority/
parent: Nginx 分享案例目录
nav_order: 6
---

# 案例 6：`location` 模式与匹配优先级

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

        # 1. 精确匹配：只匹配 /health。
        location = /health {
            default_type text/plain;
            return 200 "health: ok\n";
        }

        # 2. ^~ 前缀：命中后不再检查正则 location。
        location ^~ /assets/ {
            alias /srv/demo/assets/;
        }

        # 3. 正则匹配：匹配其他位置的 CSS/JS 文件。
        location ~* \.(?:css|js)$ {
            expires 1h;
            try_files $uri =404;
        }

        # 4. 普通前缀：匹配 /api/ 开头的请求。
        location /api/ {
            default_type application/json;
            return 200 '{"route":"api-prefix"}\n';
        }

        # 5. 最后兜底：SPA 文件回退。
        location / {
            try_files $uri $uri/ /index.html;
        }
    }
}
```

## 匹配顺序

1. 先检查精确匹配 `=`。
2. 再记录最长的普通前缀匹配。
3. 如果最长前缀带 `^~`，直接使用它，不再检查正则。
4. 否则按配置文件出现顺序检查正则 `~` / `~*`，第一个命中的正则生效。
5. 没有正则命中时，回到之前记录的最长前缀。

## 观察方式

- `/health` 命中精确匹配。
- `/assets/app.js` 命中 `^~ /assets/`，不会被 CSS/JS 正则再次处理。
- `/app.js` 命中正则 location。
- `/api/users` 命中普通前缀。
