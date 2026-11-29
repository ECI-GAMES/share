---
layout: default
title: 案例 8：OpenResty Lua Hello World
permalink: /cases/08-lua-hello/
parent: Nginx 分享案例目录
nav_order: 8
---

# 案例 8：OpenResty Lua Hello World

## 目标

说明 OpenResty 如何在 Nginx 的请求处理阶段执行 Lua。此案例不需要数据库或 Redis。

## 完整 OpenResty 配置

```nginx
events {
    worker_connections 1024;
}

http {
    lua_code_cache on;

    server {
        listen 8080;
        server_name _;

        location = /hello {
            default_type text/plain;

            content_by_lua_block {
                ngx.header.content_type = "text/plain; charset=utf-8"
                ngx.say("Hello, OpenResty!")
            }
        }
    }
}
```

## 运行

```bash
openresty -t -c "$PWD/nginx.conf"
openresty -c "$PWD/nginx.conf" -g 'daemon off;'
curl http://127.0.0.1:8080/hello
```

这里的 `content_by_lua_block` 替代了静态文件或 `proxy_pass` 的 content 阶段；OpenResty 仍然负责监听端口、匹配 `server`/`location` 和管理连接。
