---
layout: default
title: Nginx 分享案例
description: 通过 9 个可运行案例学习 Nginx 与 OpenResty。
nav_order: 1
---

## Nginx 的优点

1. 事件驱动模型适合大量并发连接、静态资源和长连接。
2. 域名路由、静态文件、反向代理、缓存和负载均衡可以统一处理。
3. 稳定的转发规则与网关。


## 九个可运行案例

### 静态资源与基础代理

先掌握 URI 到文件的映射，再把接口请求转发到后端服务。

1. [静态文件服务]({{ '/cases/static-files/' | relative_url }})
2. [接口反向代理]({{ '/cases/reverse-proxy/' | relative_url }})

### 请求治理

在代理链路上处理浏览器跨域和身份信息转换。

3. [反向代理处理 AJAX CORS]({{ '/cases/cors/' | relative_url }})
4. [Cookie 转换为 Token 请求头]({{ '/cases/cookie-to-token/' | relative_url }})

### 路由匹配与流量分发

理解 `location` 的匹配优先级，并进一步配置多后端负载均衡与故障转移。

5. [`location` 模式与匹配优先级]({{ '/cases/location-priority/' | relative_url }})
6. [负载均衡与故障转移]({{ '/cases/load-balancing/' | relative_url }})

### OpenResty/Lua 动态能力

最后从 Lua 请求处理入门，扩展到 MySQL 查询和 Redis 身份鉴权。

7. [OpenResty Lua Hello World]({{ '/cases/lua-hello/' | relative_url }})
8. [Lua 查询 MySQL]({{ '/cases/lua-mysql/' | relative_url }})
9. [Lua + Redis 用户身份鉴权]({{ '/cases/lua-redis-auth/' | relative_url }})
