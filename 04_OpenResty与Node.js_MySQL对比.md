---
layout: default
title: OpenResty 与 Node.js / MySQL 对比（附录）
permalink: /appendix/architecture/
---

# OpenResty 直连 MySQL vs Nginx 反向代理 Node.js（附录）

## 一句话区别

两种架构的关键区别不在于“都能不能查 MySQL”，而在于**谁拥有业务逻辑和数据库连接**：

- **OpenResty 直连 MySQL**：请求进入 Nginx worker 后，由 Lua 直接创建/复用 MySQL 连接、执行 SQL、组装 HTTP 响应。
- **Nginx 反向代理 Node.js**：Nginx 只负责接入、路由和转发；Node.js 进程负责业务逻辑、连接池、SQL 和 HTTP 响应。

## 请求链路对比

```text
方案 A：OpenResty 直连 MySQL

Client
  -> OpenResty/Nginx worker
       -> Lua cosocket / MySQL connection pool
            -> MySQL
       <- Lua 组装 JSON、状态码、缓存头
  <- HTTP response


方案 B：Nginx 反向代理 Node.js

Client
  -> Nginx
       -> HTTP proxy
            -> Node.js event loop
                 -> mysql2/promise connection pool
                      -> MySQL
                 <- Node.js 组装 JSON、状态码
       <- Nginx 转发响应
  <- HTTP response
```

## 方案 A：OpenResty/Lua 直接查询 MySQL

### 可运行 OpenResty 配置

下面的配置放在 `http {}` 内；它使用 OpenResty 自带的 `content_by_lua_block` 和 `resty.mysql`。数据库连接信息通过环境变量注入，不把密码写进配置。

```nginx
lua_package_path '$prefix/lua/?.lua;/works/?.lua;/works/src/?.lua;;';

server {
    listen 8080;
    server_name openresty.example.test;

    location = /api/users {
        default_type application/json;

        content_by_lua_block {
            local cjson = require "cjson.safe"
            local mysql = require "resty.mysql"

            local db, err = mysql:new()
            if not db then
                ngx.status = ngx.HTTP_INTERNAL_SERVER_ERROR
                ngx.say(cjson.encode({ error = "create mysql client failed" }))
                ngx.log(ngx.ERR, err or "unknown mysql client error")
                return
            end

            db:set_timeout(1000)

            local ok, connect_err = db:connect({
                host = os.getenv("MYSQL_HOST") or "127.0.0.1",
                port = tonumber(os.getenv("MYSQL_PORT") or "3306"),
                database = os.getenv("MYSQL_DATABASE") or "app",
                user = os.getenv("MYSQL_USER") or "app",
                password = os.getenv("MYSQL_PASSWORD") or "",
                charset = "utf8mb4",
                max_packet_size = 1024 * 1024,
                pool = "app_mysql",
                pool_size = 10,
                backlog = 10,
            })

            if not ok then
                db:close()
                ngx.status = ngx.HTTP_BAD_GATEWAY
                ngx.say(cjson.encode({ error = "mysql unavailable" }))
                ngx.log(ngx.ERR, connect_err or "mysql connect failed")
                return
            end

            local rows, query_err = db:query(
                "SELECT id, name FROM users ORDER BY id DESC LIMIT 20"
            )

            if not rows then
                db:close()
                ngx.status = ngx.HTTP_INTERNAL_SERVER_ERROR
                ngx.say(cjson.encode({ error = "query failed" }))
                ngx.log(ngx.ERR, query_err or "mysql query failed")
                return
            end

            local released, release_err = db:set_keepalive(60000, 10)
            if not released then
                db:close()
                ngx.log(ngx.ERR, release_err or "mysql keepalive failed")
            end

            ngx.header.content_type = "application/json; charset=utf-8"
            ngx.say(cjson.encode(rows))
        }
    }
}
```

### 这段代码的关键点

1. **使用 cosocket**：`resty.mysql` 是 OpenResty 生态的非阻塞 I/O 客户端，不能在 worker 中使用会阻塞事件循环的普通同步网络库。
2. **连接池按 worker 生效**：如果有 `N` 个 Nginx worker，配置 `pool_size=10` 时，理论上连接池容量上限大致是 `N × 10`，还要结合实际活跃连接和 MySQL 最大连接数评估。
3. **连接必须归还**：查询成功后使用 `set_keepalive`；连接失败、查询失败或连接不可复用时使用 `close`。
4. **错误响应在边缘生成**：Lua 直接决定 HTTP 状态码、响应体和日志，少了一跳 HTTP，但网关也承担了更多业务责任。

## 方案 B：Nginx 反向代理 Node.js，Node.js 查询 MySQL

### 可运行 Nginx 配置

```nginx
upstream node_api_backend {
    server 127.0.0.1:3000;
    keepalive 32;
}

server {
    listen 8080;
    server_name node.example.test;

    location /api/ {
        proxy_http_version 1.1;
        proxy_set_header Connection "";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_connect_timeout 3s;
        proxy_read_timeout 30s;
        proxy_pass http://node_api_backend;
    }
}
```

### 可运行 Node.js 示例

安装依赖：

```bash
npm install express mysql2
```

`server.js`：

```javascript
const express = require('express');
const mysql = require('mysql2/promise');

const app = express();
const port = Number(process.env.PORT || 3000);

const pool = mysql.createPool({
  host: process.env.MYSQL_HOST || '127.0.0.1',
  port: Number(process.env.MYSQL_PORT || 3306),
  database: process.env.MYSQL_DATABASE || 'app',
  user: process.env.MYSQL_USER || 'app',
  password: process.env.MYSQL_PASSWORD || '',
  charset: 'utf8mb4',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

app.get('/api/users', async (req, res, next) => {
  try {
    const [rows] = await pool.execute(
      'SELECT id, name FROM users ORDER BY id DESC LIMIT 20'
    );
    res.type('application/json').json(rows);
  } catch (error) {
    next(error);
  }
});

app.use((error, req, res, next) => {
  console.error(error);
  res.status(500).json({ error: 'internal server error' });
});

app.listen(port, () => {
  console.log(`Node API listening on ${port}`);
});
```

### 这段代码的关键点

1. **Nginx 不理解业务响应**：它主要负责 TLS、路由、代理头、超时和连接复用；HTTP 状态码和 JSON 由 Node.js 产生。
2. **连接池属于 Node.js 进程**：多个 Node.js 实例时，连接上限大致是 `实例数 × connectionLimit`，需要和 MySQL 连接上限配套。
3. **使用参数化查询**：即使示例查询没有外部参数，也应保持 `execute(sql, params)` 的习惯，避免字符串拼接 SQL。
4. **业务错误边界更清楚**：数据库错误、事务、重试、领域校验和统一异常处理中间件都在 Node.js 内聚合。

## 两种方案的核心差异

| 对比维度 | OpenResty 直连 MySQL | Nginx 反向代理 Node.js |
| --- | --- | --- |
| 请求跳数 | 少一跳，Lua 直接访问 MySQL | 多一跳：Nginx → Node.js → MySQL |
| 业务位置 | Nginx worker 内的 Lua | Node.js 应用进程 |
| 连接池 | 通常按 worker 分池 | 通常按 Node.js 进程分池 |
| 数据库能力 | 适合简单查询、轻量读模型 | 更适合事务、复杂查询、ORM、写流程 |
| 响应生成 | `ngx.status`、`ngx.header`、`ngx.say` | `res.status()`、`res.json()` |
| 阻塞风险 | Lua 中误用阻塞库会拖住 worker | Node.js 中误用同步 API 会阻塞 event loop |
| 故障影响 | 数据库慢可能直接拖累网关 worker | 数据库慢主要隔离在 Node.js 服务，但仍会占满连接池 |
| 扩展性 | 网关配置与业务代码耦合更紧 | 业务代码独立，测试和扩展更方便 |
| 发布方式 | 常需要重启/reload OpenResty 使 Lua 生效 | 可独立发布 Node.js 服务，Nginx 配置相对稳定 |
| 最适合 | 边缘聚合、简单读接口、缓存前置、动态小页面 | 核心业务、复杂 API、事务、队列、领域逻辑 |

## 连接池数量是最容易忽略的差异

### OpenResty

```text
可能的 MySQL 连接规模
    ≈ Nginx worker 数 × 每 worker pool_size

例：4 个 worker × 10 个连接池容量
    ≈ 40 个连接上限（还要考虑活跃连接、空闲连接和失败重连）
```

### Node.js

```text
可能的 MySQL 连接规模
    ≈ Node.js 实例数 × connectionLimit

例：4 个 Node.js 实例 × 10 个连接池容量
    ≈ 40 个连接上限
```

两者的乘法关系很像，但生命周期和故障边界不同：OpenResty 的连接池随着 worker 管理，Node.js 的连接池随着应用进程管理。扩容 worker 或应用实例前，都应重新核算 MySQL 的 `max_connections`、连接超时和排队长度。

## 如何做选型

### 更适合 OpenResty 直连 MySQL

- 只读、短耗时、结构稳定的边缘数据。
- 需要把数据库配置直接渲染成 HTML/JSON，并且希望少一跳网络开销。
- 已经有成熟的 Lua 连接池、超时、错误处理和监控封装。
- 业务逻辑简单，不需要长事务、复杂领域模型或大量第三方 SDK。

### 更适合 Nginx + Node.js

- 复杂业务规则、事务、多表写入、队列、文件处理和第三方 API 编排。
- 需要使用 Node.js 生态、ORM、测试框架、日志和 APM。
- 希望数据库访问与网关职责解耦，业务服务可以独立扩容和发布。
- 需要多个入口（HTTP、定时任务、消息消费者）复用同一套业务逻辑。

### 推荐的折中架构

```text
Client
  -> Nginx/OpenResty
       - TLS
       - location 路由
       - CORS / 限流 / 缓存
       - 少量边缘逻辑
       -> Node.js API
            - 认证后的业务逻辑
            - MySQL 连接池
            - 事务与领域校验
            - 统一错误处理
```

## 放回当前项目看

- 当前项目的 `src/infrastructure/mysql/pool.lua`、`src/service/view_source.lua` 属于“OpenResty 直连 MySQL”模式：Lua 负责连接、查询、归还连接，并直接由 `content_by_lua_block` 输出页面。
- 当前项目各个 vhost 中的 `proxy_pass` 属于“网关代理业务服务”模式；但仅凭 Nginx 配置无法判断上游一定是 Node.js，上游也可能是 Java、Go、Python 或其他 HTTP 服务。
- 分享时可以把两种模式并排展示：左侧是“网关内聚合”，右侧是“网关转发、应用持有数据库”，最后强调职责边界而不是单纯比较性能。

## 最后一句总结

> OpenResty 直连 MySQL 的优势是路径短、边缘响应快；Nginx + Node.js 的优势是业务边界清晰、应用生态完整。真正的决策点是：这段数据库逻辑应该属于“网关能力”，还是属于“业务服务”。

