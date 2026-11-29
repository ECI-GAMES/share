---
layout: default
title: 静态资源与外部资源
permalink: /chapters/static-and-assets/
---

# 静态资源与外部资源

## 本章目标

把“本机静态站点”和“外部 OSS/CDN 资源”放到同一个请求模型里理解，快速定位 SPA 刷新、资源路径和跨域问题。

## 三个关键判断

- **`root` 还是 `alias`**：两者对 URI 到文件路径的拼接方式不同，目录末尾和 `location` 写法必须一起检查。
- **是否需要 `try_files` 回退**：SPA 的前端路由不一定对应真实文件，回退到入口 HTML 后，静态资源路径仍要能正确解析。
- **跨域发生在哪一层**：浏览器看到的 CORS 响应头来自最终响应；如果资源经过 Nginx 代理，Host、SNI、状态码和响应头都可能需要重新适配。

## 当前项目中的取舍

网关同时托管 Trace、Geo 等 SPA，并把 OSS 图片、WASM 和其他外部资源包装成统一路径。这样前端只依赖稳定的域名和路径，后端资源位置可以独立调整。

## 现场只保留一个对比

```text
SPA 页面请求：    /trace/feature  → try_files → /trace/index.html
外部资源请求：    /out/images/x   → proxy_pass → OSS/CDN
```

两者都可以由 Nginx 统一入口，但前者的核心是本地文件回退，后者的核心是上游 Host、TLS 和 CORS 适配，不要用同一套排查方法处理。

完整配置和案例见[完整案例卡片]({{ '/appendix/cases/' | relative_url }})中的案例四～五。
