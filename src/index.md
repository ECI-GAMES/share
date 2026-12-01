---
layout: default
title: Nginx 分享案例
description: 通过 9 个可运行案例学习 Nginx 与 OpenResty。
nav_order: 1
---

## Nginx 的特点

1. 事件驱动模型适合大量并发连接、静态资源和长连接。
2. 域名路由、静态文件、反向代理、缓存和负载均衡可以统一处理。
3. 稳定的转发规则与网关。


## 1 静态资源与反向代理

1. [静态文件服务]({{ '/cases/static-files/' | relative_url }})
2. [接口反向代理]({{ '/cases/reverse-proxy/' | relative_url }})

## 2 请求处理

3. [反向代理处理 AJAX CORS]({{ '/cases/cors/' | relative_url }})
4. [Cookie 转换为 Token 请求头]({{ '/cases/cookie-to-token/' | relative_url }})

## 3 路由匹配与转发

5. [`location` 模式与匹配优先级]({{ '/cases/location-priority/' | relative_url }})
6. [负载均衡与故障转移]({{ '/cases/load-balancing/' | relative_url }})

## 4 OpenResty/Lua 动态能力


7. [OpenResty Lua Hello World]({{ '/cases/lua-hello/' | relative_url }})
8. [Lua 查询 MySQL]({{ '/cases/lua-mysql/' | relative_url }})
9. [Lua + Redis 用户身份鉴权]({{ '/cases/lua-redis-auth/' | relative_url }})
