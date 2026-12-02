---
layout: default
title: Lua 查询 MySQL
permalink: /cases/lua-mysql/
nav_order: 9
---

# Lua 查询 MySQL

#### 数据库表示例

```sql
CREATE TABLE `count` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `session` CHAR(36) NOT NULL UNIQUE COMMENT '用户 ID',
    `size` BIGINT NOT NULL DEFAULT 0 COMMENT '访问次数',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB;
```

#### Nginx 配置

```nginx
server {
    listen 8080;
    server_name _;

    location = /count {
        default_type text/plain;
        charset utf-8;

        content_by_lua_block {
            local test = require "demo"

            test.reader()
        }
    }
}
```

#### Lua 代码

`/data/lua/mysql.lua`

```lua
local resty_mysql = require "resty.mysql"

local _M = {}

function _M.connect()
    -- 每次请求创建独立客户端对象，避免在模块级共享连接对象。
    local db, err = resty_mysql:new()
    if not db then
        return nil, "failed to create mysql client: " .. (err or "unknown error")
    end

    db:set_timeout(1000)

    -- connect 的 pool_size/backlog 用于限制每个 worker 的连接池和等待队列。
    local ok, connect_err, errcode, sqlstate = db:connect({
        host = "127.0.0.1",
        port = 3306,
        database = "demo",
        user = "admin",
        password = "123456",
        charset = "utf8mb4",
        max_packet_size = 1024 * 1024,
        pool_size = 10,
    })
    if not ok then
        db:close()
        return nil, connect_err, errcode, sqlstate
    end

    return db
end

function _M.release(db)
    if not db then
        return nil, "mysql client is required"
    end

    local ok, err = db:set_keepalive(60000, 10)
    if not ok then
        db:close()
        return nil, err
    end

    return true
end

return _M
```

`/data/lua/demo.lua`

```lua
local pool = require "mysql"
local random = require "resty.random"
local resty_string = require "resty.string"

local _M = {}

-- 生成36位字符此
local function new_uuid()
    -- 实际应用中应转换为正常的 UUID 逻辑
    return resty_string.to_hex(assert(random.bytes(18, true)))
end

-- 获取访问次数, 并加1
local function count(db, session_id)
    -- quote_sql_str 会添加引号并转义，避免 SQL 注入
    local session = ngx.quote_sql_str(session_id)

    -- 查询当前访问次数
    local result, err = db:query("SELECT `size` FROM `count` " .. "WHERE `session` = " ..  session .. " LIMIT 1")
    if not result then
        return nil, err
    end

    local size
    local sql

    if not result[1] then
        -- 首次访问
        size = 1
        sql = "INSERT INTO `count` (`session`, `size`) " .. "VALUES (" .. session .. ", 1)"
    else
        -- 访问次数加 1
        size = tonumber(result[1].size) + 1
        sql = "UPDATE `count` SET `size` = " .. size .. " WHERE `session` = " .. session
    end

    result, err = db:query(sql)
    if not result then
        return nil, err
    end

    return size
end

function _M.reader()
    -- OpenResty 会自动从 Cookie 中读取 session_id
    local session_id = ngx.var.cookie_session_id

    -- Cookie 不存在时, 生成新的 UUID
    if not session_id then
        session_id = new_uuid()
        -- 设置 Cookie
        ngx.header["Set-Cookie"] = "session_id=" .. session_id .. "; Path=/; HttpOnly; SameSite=Lax"
    end

    local db, connect_err = pool.connect()
    if not db then
        ngx.status = ngx.HTTP_INTERNAL_SERVER_ERROR
        ngx.say("failed to connect to mysql: ", connect_err or "unknown error")
        return
    end

    local size, query_err = count(db, session_id)

    -- 释放数据库连接
    pool.release(db)
    if not size then
        ngx.status = ngx.HTTP_INTERNAL_SERVER_ERROR
        ngx.say("failed to update count: ", query_err or "unknown error")
        return
    end

    ngx.say("count: ", size)
    return ngx.exit(ngx.HTTP_OK)
end

return _M
```

## 技巧

- `/data/lua/mysql.lua` 使用官方提供的 `resty.mysql` 模块创建数据库对象并配置连接池。
- `/data/lua/demo.lua` 访问数据库对象进行增删改查。
