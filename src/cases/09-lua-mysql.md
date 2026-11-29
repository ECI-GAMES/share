---
layout: default
title: 案例 9：Lua 查询 MySQL
permalink: /cases/09-lua-mysql/
parent: Nginx 分享案例目录
nav_order: 9
---

# 案例 9：Lua 查询 MySQL

## 目标

用最少代码完成一次查询，并演示超时、错误返回和连接复用。示例依赖 `lua-resty-mysql`。

## 前置条件

```bash
opm get openresty/lua-resty-mysql
```

准备一个示例表：

```sql
CREATE DATABASE demo CHARACTER SET utf8mb4;
CREATE USER 'demo'@'127.0.0.1' IDENTIFIED BY 'demo-password';
GRANT SELECT ON demo.* TO 'demo'@'127.0.0.1';
USE demo;
CREATE TABLE demo_user (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);
INSERT INTO demo_user (id, name) VALUES (1, 'Alice');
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

        location = /user/1 {
            default_type application/json;

            content_by_lua_block {
                local mysql = require "resty.mysql"
                local cjson = require "cjson.safe"

                local function fail(status, message)
                    ngx.status = status
                    ngx.header.content_type = "application/json; charset=utf-8"
                    ngx.say(cjson.encode({ error = message }))
                    return ngx.exit(status)
                end

                local db, err = mysql:new()
                if not db then
                    return fail(500, "create mysql client failed: " .. (err or "unknown"))
                end

                db:set_timeout(1000)

                local ok, connect_err = db:connect({
                    host = "127.0.0.1",
                    port = 3306,
                    database = "demo",
                    user = "demo",
                    password = "demo-password",
                    charset = "utf8mb4",
                    max_packet_size = 1024 * 1024
                })

                if not ok then
                    return fail(502, "mysql connect failed: " .. (connect_err or "unknown"))
                end

                local rows, query_err = db:query(
                    "SELECT id, name FROM demo_user WHERE id = 1 LIMIT 1"
                )

                if not rows then
                    db:close()
                    return fail(502, "mysql query failed: " .. (query_err or "unknown"))
                end

                local keepalive_ok, keepalive_err = db:set_keepalive(10000, 10)
                if not keepalive_ok then
                    ngx.log(ngx.WARN, "mysql keepalive failed: ", keepalive_err or "unknown")
                end

                ngx.header.content_type = "application/json; charset=utf-8"
                ngx.say(cjson.encode({ data = rows[1] or {} }))
            }
        }
    }
}
```

## 讲解重点

- `lua-resty-mysql` 使用 OpenResty cosocket，代码中仍然必须设置超时。
- 连接成功后使用 `set_keepalive`，不要每个请求都无条件建立新连接。
- 示例使用固定 SQL 只为演示基础链路；真实参数应使用安全的参数化或严格校验。
