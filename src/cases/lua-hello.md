---
layout: default
title: OpenResty Lua Hello World
permalink: /cases/lua-hello/
nav_order: 8
---

# OpenResty Lua Hello World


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
    return "Hello OpenResty!"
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
