# Nginx / OpenResty 技术分享站

这是一个面向 GitHub Pages 的 Nginx / OpenResty 技术分享项目，内容从真实网关场景抽象而来，适合用于技术分享、团队培训和配置复盘。

当前推荐按 40 分钟进行分享：主讲聚焦 5 个主题块，完整案例和网络治理专题作为现场追问或后续分享的备选材料。

在线阅读入口：打开仓库发布后的 GitHub Pages 首页即可按主题浏览全部内容。

## 内容导航

- [项目画像与分享主线](00_分享目录与项目画像.md)：了解项目架构、选型边界和整套分享的组织方式。
- [入口、路由与上游适配](chapters/01-routing-and-upstream.md)：从 HTTPS、`location` 到 `proxy_pass`，建立一条完整请求链。
- [静态资源与外部资源](chapters/02-static-and-assets.md)：聚焦 SPA、OSS/CDN、`try_files` 和 CORS 的工程边界。
- [WebSocket 与响应体改写](chapters/03-websocket-and-rewrite.md)：讲清连接升级和 `sub_filter` 的冲突点。
- [OpenResty/Lua 能力边界](chapters/04-openresty-lua-boundary.md)：讨论动态页面、ETag、异步埋点和业务服务边界。
- [发布验证与结论](chapters/05-release-and-verification.md)：从 `nginx -t`、只读挂载和日志验证发布闭环。

### 附录

- [完整案例卡片](01_案例卡片.md)：按问题、配置、收益和风险拆分的完整案例。
- [配置映射与讲解提示](02_配置映射与讲解提示.md)：将案例映射到真实配置，并区分已生效能力和预留能力。
- [网络治理补充案例](03_网络补充案例.md)：限流、缓存、故障转移、灰度、鉴权、流量镜像、优雅 reload、状态监控、大文件分片和 gzip 预压缩。
- [OpenResty 与 Node.js / MySQL 对比](04_OpenResty与Node.js_MySQL对比.md)：比较网关直连数据库和独立业务服务的架构边界。

主讲顺序、时间分配和备选案例以[项目画像与分享主线](00_分享目录与项目画像.md)中的“40 分钟主讲目录”为准。

## 阅读约定

- 配置示例默认按“可粘贴到 `http {}` 或作为独立 `nginx.conf` 片段”编写；域名、端口、证书路径和后端地址需要替换成实际环境值。
- `limit_req_zone`、`limit_conn_zone`、`proxy_cache_path`、`map`、`split_clients` 等指令放在 `http {}` 层级；`server` 和 `location` 片段放在对应的 `http {}` 内。
- OpenResty 案例依赖 Lua 模块；`auth_request`、`mirror`、`stub_status`、`slice` 等案例需要确认镜像已编译对应模块。
- 数据库密码、证书内容、内网地址等敏感值均使用占位符或抽象名称，不应直接替换为真实凭据后提交。
- 分享时建议把“配置片段”和“请求流转图”放在同一页，把风险点放在下一页作为复盘。

## 本地预览

安装 Ruby 和 Bundler 后，在项目根目录执行：

```bash
bundle install
bundle exec jekyll serve
```

然后访问 `http://127.0.0.1:4000`。

## GitHub Pages 发布

项目已包含 `.github/workflows/pages.yml`。将仓库推送到 GitHub 后，在仓库的 **Settings → Pages → Build and deployment** 中选择 **GitHub Actions**，之后推送到 `master` 分支即可自动构建和发布。

