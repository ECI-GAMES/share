---
layout: default
title: Nginx / OpenResty 技术分享
description: 从请求进入网关，到请求被治理，再到网关承载轻量业务能力。
---

## 从请求进入网关，到请求被治理

这是一套围绕真实 Nginx / OpenResty 网关场景整理的技术分享资料，覆盖统一入口、精确路由、协议适配、静态站点、对象存储、Lua 动态渲染、可观测性与发布运维。

## 开始阅读

| 主题 | 内容 |
| --- | --- |
| [项目画像与分享主线]({{ '/guide/' | relative_url }}) | 先建立整体架构认知，了解项目画像、选型边界和分享主线。 |
| [入口、路由与上游适配]({{ '/chapters/routing-and-upstream/' | relative_url }}) | 从 HTTPS、`location` 到 `proxy_pass`，建立一条完整请求链。 |
| [静态资源与外部资源]({{ '/chapters/static-and-assets/' | relative_url }}) | 聚焦 SPA、OSS/CDN、`try_files` 和 CORS 的工程边界。 |
| [WebSocket 与响应体改写]({{ '/chapters/websocket-and-rewrite/' | relative_url }}) | 讲清连接升级和 `sub_filter` 的冲突点。 |
| [OpenResty/Lua 能力边界]({{ '/chapters/openresty-lua-boundary/' | relative_url }}) | 讨论动态页面、ETag、异步埋点和业务服务边界。 |
| [发布验证与结论]({{ '/chapters/release-and-verification/' | relative_url }}) | 从 `nginx -t`、只读挂载和日志验证发布闭环。 |

## 附录

- [完整案例卡片]({{ '/appendix/cases/' | relative_url }})
- [配置映射与讲解提示]({{ '/appendix/mapping/' | relative_url }})
- [网络治理补充案例]({{ '/appendix/network/' | relative_url }})
- [OpenResty 与 Node.js / MySQL 对比]({{ '/appendix/architecture/' | relative_url }})

## 适合谁

- 需要维护多域名、多后端和多类型静态资源入口的开发与运维人员。
- 希望系统理解 `location`、`proxy_pass`、TLS、真实 IP、WebSocket 和 SPA 回退的工程师。
- 正在评估是否使用 OpenResty/Lua 承载轻量边缘逻辑的团队。

## 使用提示

文档中的域名、端口、证书路径、数据库连接和上游地址均应视为示例。上线前请结合实际网络拓扑、编译模块、超时策略、权限和故障降级方案进行验证。
