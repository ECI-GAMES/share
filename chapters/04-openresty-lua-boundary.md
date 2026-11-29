---
layout: default
title: OpenResty/Lua 能力边界
permalink: /chapters/openresty-lua-boundary/
---

# OpenResty/Lua 能力边界

## 本章目标

用动态页面、ETag 和异步 pageview 埋点说明 OpenResty 能做什么，同时明确哪些逻辑不应继续堆进网关。

## Nginx 与 OpenResty 的区别

OpenResty 不是与 Nginx 完全并列的另一套网关，而是以 Nginx 为核心，集成 LuaJIT、Lua 模块和其他扩展模块的 Web 平台。没有 Lua 逻辑时，常规 `server`、`location`、`proxy_pass` 和静态文件配置通常与 Nginx 很接近；启用 Lua 后，网关才获得动态编程能力。

| 对比项 | Nginx | OpenResty |
| --- | --- | --- |
| 核心定位 | Web 服务器、反向代理、缓存和负载均衡 | 基于 Nginx 的可编程 Web/网关平台 |
| 主要优势 | 稳定、高效、资源开销低、运维边界清晰 | 保留 Nginx 网络模型，并能在请求阶段运行 Lua |
| 适合场景 | TLS、路由、静态资源、反向代理和负载均衡 | 动态路由、鉴权、聚合、边缘渲染和旁路任务 |
| 主要代价 | 复杂动态逻辑通常需要独立服务 | 技术栈、调试、版本和故障边界更复杂 |

这里的关键不是“OpenResty 是否更强”，而是“动态逻辑放在哪里更合适”：稳定的网络转发优先使用 Nginx 配置，轻量且紧贴请求链路的逻辑可以使用 OpenResty/Lua，复杂业务仍交给独立服务。

## 两个轻量场景

1. **动态页面**：Lua 从配置源读取数据，生成 HTML，并用 ETag 让未变化的内容返回 `304`。
2. **异步埋点**：主请求先返回，pageview 记录通过 timer 进入旁路流程，避免用户请求等待写入完成。

## 必须讲清的边界

- Lua 代码必须遵守非阻塞约束；网络、数据库和文件操作都要设置超时、连接复用和失败降级。
- ETag 适合减少重复传输，不等于解决了数据一致性和缓存失效问题。
- timer 适合旁路任务，不适合承载必须与主请求强一致的写操作。
- 复杂业务流程、事务和长期演进的领域逻辑，仍应交给独立业务服务。

## 选型结论

```text
稳定转发、静态资源、TLS、负载均衡  → Nginx 配置
轻量动态路由、鉴权、聚合、边缘渲染  → OpenResty/Lua
复杂业务、事务、长耗时任务          → 独立业务服务
```

完整案例见[完整案例卡片]({{ '/appendix/cases/' | relative_url }})中的案例六～七；架构取舍见[OpenResty 与 Node.js / MySQL 对比]({{ '/appendix/architecture/' | relative_url }})。
