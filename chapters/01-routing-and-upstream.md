---
layout: default
title: 入口、路由与上游适配
permalink: /chapters/routing-and-upstream/
---

# 入口、路由与上游适配

## 本章目标

用一条请求把 HTTPS 入口、域名识别、`location` 匹配、路径重写和上游转发串起来。面向有经验的听众，重点不是记住指令，而是建立配置冲突时的排查顺序。

## 一条请求的判断链

```text
客户端请求
  → TLS / SNI
  → server_name
  → location 匹配
  → rewrite / proxy_pass
  → 上游服务
```

## 现场只强调三件事

1. **先确认请求进入了哪个 `server`**：Host、SNI、证书和真实客户端 IP 是请求身份的基础。
2. **再确认命中了哪个 `location`**：精确匹配、普通前缀、`^~` 和正则的优先级，往往比 `proxy_pass` 本身更容易造成误判。
3. **最后确认转发后的路径**：`rewrite`、`proxy_pass` 末尾的 `/`、查询参数和转发头共同决定后端实际收到的请求。

## 当前项目中的落点

多个域名共用 80/443 入口，同一域名下同时存在 API、SPA、OSS、工具服务和动态页面。网关的价值是把这些外部路径统一成稳定的访问契约，而不是简单地把所有请求转发到同一个后端。

## 结论

排查 404、证书异常或后端路由错误时，按“`server` → `location` → 重写结果 → 上游请求”的顺序检查，比直接修改 `proxy_pass` 更有效。

完整配置和案例见[完整案例卡片]({{ '/appendix/cases/' | relative_url }})中的案例一～三。
