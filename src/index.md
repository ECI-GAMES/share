---
layout: default
title: Nginx 分享案例
description: 通过 10 个可运行案例学习 Nginx 与 OpenResty。
nav_order: 1
---

## 从静态文件到 Lua 鉴权

这是一套面向有工作经验听众的 Nginx / OpenResty 分享案例。每个主案例都提供完整配置，重点讲清一个可以复用的工程问题。

## 开始阅读

| 主题 | 内容 |
| --- | --- |
| [分享目录与运行约定]({{ '/guide/' | relative_url }}) | 查看 10 个案例的顺序、运行前提和项目映射。 |
| [案例 1：Nginx 的优点]({{ '/cases/01-nginx-overview/' | relative_url }}) | 用最少内容建立 Nginx 的基本认知。 |
| [案例 2：静态文件服务]({{ '/cases/02-static-files/' | relative_url }}) | 区分 `root`、`alias` 和 `try_files`。 |
| [案例 3：反向代理]({{ '/cases/03-reverse-proxy/' | relative_url }}) | 把 `/api/` 转发到后端服务。 |
| [案例 4～7：请求治理与流量分发]({{ '/guide/' | relative_url }}) | 从 CORS、Cookie、`location` 到负载均衡。 |
| [案例 8～10：OpenResty/Lua]({{ '/guide/' | relative_url }}) | 从 Hello World 到 MySQL 和 Redis 鉴权。 |

## 全部案例

| 编号 | 案例 |
| --- | --- |
| 1 | [Nginx 的优点与适用边界]({{ '/cases/01-nginx-overview/' | relative_url }}) |
| 2 | [静态文件服务]({{ '/cases/02-static-files/' | relative_url }}) |
| 3 | [静态文件与接口反向代理]({{ '/cases/03-reverse-proxy/' | relative_url }}) |
| 4 | [反向代理处理 AJAX CORS]({{ '/cases/04-cors/' | relative_url }}) |
| 5 | [Cookie 转换为 Token 请求头]({{ '/cases/05-cookie-to-token/' | relative_url }}) |
| 6 | [`location` 模式与匹配优先级]({{ '/cases/06-location-priority/' | relative_url }}) |
| 7 | [负载均衡与故障转移]({{ '/cases/07-load-balancing/' | relative_url }}) |
| 8 | [OpenResty Lua Hello World]({{ '/cases/08-lua-hello/' | relative_url }}) |
| 9 | [Lua 查询 MySQL]({{ '/cases/09-lua-mysql/' | relative_url }}) |
| 10 | [Lua + Redis 用户身份鉴权]({{ '/cases/10-lua-redis-auth/' | relative_url }}) |

## 适合谁

- 需要维护多域名、多后端和多类型静态资源入口的开发与运维人员。
- 希望系统理解 `location`、`proxy_pass`、TLS、真实 IP、WebSocket 和 SPA 回退的工程师。
- 正在评估是否使用 OpenResty/Lua 承载轻量边缘逻辑的团队。

## 使用提示

文档中的域名、端口、证书路径、数据库连接和上游地址均应视为示例。上线前请结合实际网络拓扑、编译模块、超时策略、权限和故障降级方案进行验证。
