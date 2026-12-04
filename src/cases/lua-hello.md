---
layout: default
title: Hello World
permalink: /cases/lua-hello/
nav_order: 8
---

# Lua Hello World

使用 [`OpenResty`](https://openresty.org/cn/) 可以进行编程, `OpenResty` 在 Nginx 的基础上集成了 `Lua` 虚拟机, 同时 `OpenResty` 还包含了大量的 Nginx 三方模块，在使用 Lua 编写服务器逻辑时更加便捷。

## 配置

```nginx
server {
    listen 8080;
    server_name _;

    location = /hello {
        default_type text/plain;
        charset utf-8;

        content_by_lua_block {
            ngx.say("Hello!")
        }
    }
}
```

`/data/lua/demo.lua`：

```lua
local _M = {}

function _M.message()
    return "Hello!"
end

return _M
```

```nginx

server {
    listen 8080;
    server_name _;

    location = /hello {
        default_type text/plain;
        charset utf-8;

        content_by_lua_block {
            local demo = require "demo"

            text = demo.message()

            ngx.status = ngx.HTTP_OK
            ngx.say(text)
        }
    }
}
```


## 技巧

这里的 `content_by_lua_block` 可以理解为处理当前 location 的 content 内容。
