---
layout: default
title: WebSocket 与响应体改写
permalink: /chapters/websocket-and-rewrite/
---

# WebSocket 与响应体改写

## 本章目标

只讨论一个高价值冲突：WebSocket 是连接升级问题，`sub_filter` 是 HTTP 响应体改写问题，两者不能按同一条链路处理。

## 两条不同的处理链

```text
WebSocket：客户端 → Upgrade 请求头 → Nginx → HTTP/1.1 上游 → 长连接
响应改写：  上游 HTTP 响应 → 响应体过滤器 → 浏览器
```

## 现场检查清单

- WebSocket 代理是否启用 HTTP/1.1，并正确转发 `Upgrade` 和 `Connection`？
- 长连接的 `proxy_read_timeout` 是否符合业务心跳和空闲时间？
- `sub_filter` 处理的是否真的是普通 HTTP 响应，而不是已经升级的连接？
- 响应是否被压缩、缓存或改变了 `Content-Type`，导致改写条件不成立？

## 结论

配置中同时出现 WebSocket 和响应体改写时，应先按 URI 或上游类型拆开验证；不要期待一个全局响应过滤规则能安全覆盖所有代理请求。

完整配置和案例见[完整案例卡片]({{ '/appendix/cases/' | relative_url }})中的案例八。
