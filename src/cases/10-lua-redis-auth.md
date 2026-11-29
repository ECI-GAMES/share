---
layout: default
title: 案例 10：Lua + Redis 用户身份鉴权
permalink: /cases/10-lua-redis-auth/
parent: Nginx 分享案例目录
nav_order: 10
---

# 案例 10：Lua + Redis 用户身份鉴权

## 目标

请求携带 `Cookie: token=abc123` 时，在代理业务前访问 Redis，读取 `session:abc123` 对应的用户 ID；查到用户后，把 `X-User-Id` 转发给后端。

## 前置数据

```bash
redis-cli SET session:abc123 user-1001 EX 3600
```

OpenResty 安装包通常包含 `resty.redis`；如果当前环境没有该库，可以安装：

```bash
opm get openresty/lua-resty-redis
```

## 完整 OpenResty 配置

```nginx
events {
    worker_connections 1024;
}

http {
    lua_package_path "/usr/local/openresty/site/lualib/?.lua;;";

    server {
        listen 8080;
        server_name _;

        location /private/ {
            access_by_lua_block {
                local redis = require "resty.redis"

                local function deny(status, message)
                    ngx.status = status
                    ngx.header.content_type = "application/json; charset=utf-8"
                    ngx.say('{"error":"' .. message .. '"}')
                    return ngx.exit(status)
                end

                local token = ngx.var.cookie_token
                if not token or token == "" then
                    return deny(401, "missing token cookie")
                end

                local red = redis:new()
                red:set_timeout(1000)

                local ok, connect_err = red:connect("127.0.0.1", 6379)
                if not ok then
                    return deny(503, "redis unavailable")
                end

                local user_id, get_err = red:get("session:" .. token)
                if get_err then
                    red:set_keepalive(10000, 20)
                    return deny(503, "redis lookup failed")
                end

                if not user_id or user_id == ngx.null then
                    red:set_keepalive(10000, 20)
                    return deny(401, "invalid token")
                end

                ngx.req.set_header("X-User-Id", user_id)

                local keepalive_ok, keepalive_err = red:set_keepalive(10000, 20)
                if not keepalive_ok then
                    ngx.log(ngx.WARN, "redis keepalive failed: ", keepalive_err or "unknown")
                end
            }

            proxy_http_version 1.1;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-User-Id $http_x_user_id;
            proxy_pass http://127.0.0.1:3000;
        }

        location = /health {
            default_type text/plain;
            return 200 "gateway: ok\n";
        }
    }
}
```

## 讲解重点

- `access_by_lua_block` 在代理请求发往后端前执行鉴权。
- Redis 不可用时返回 `503`，无 Token 或 Token 无效时返回 `401`。
- `ngx.req.set_header` 只把已验证身份传给后端，不把 Redis 密钥或原始 Token 暴露给业务服务。
- `resty.redis` 对象必须在请求内创建，不能保存为 worker 级别的全局共享对象。
