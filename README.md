# Nginx 技术分享素材

这组素材基于 `D:\works\docm\docker\openresty` 的当前实现整理，目标是直接拆分成 PPT 的章节、案例页和讲解备注。

## 文件说明

- `00_分享目录与项目画像.md`：分享主线、架构画像和建议目录。
- `01_案例卡片.md`：可直接制作成 PPT 的案例卡片，每个案例包含背景、可运行配置、收益和注意事项。
- `02_配置映射与讲解提示.md`：案例与真实配置文件的对应关系，以及“当前已生效”和“代码中存在但尚未接入”的辨析。
- `03_网络补充案例.md`：基于 Nginx 官方资料补充的生产型案例，包含限流、缓存、故障转移、灰度、鉴权、流量镜像、优雅 reload、状态监控、大文件分片和 gzip 预压缩。
- `04_OpenResty与Node.js_MySQL对比.md`：OpenResty/Lua 直连 MySQL 与 Nginx 反向代理 Node.js、由 Node.js 查询 MySQL 的架构对比。

## 阅读约定

- 配置示例默认按“可粘贴到 `http {}` 或作为独立 `nginx.conf` 片段”编写；其中的域名、端口、证书路径和后端地址需要替换成实际环境值。
- `limit_req_zone`、`limit_conn_zone`、`proxy_cache_path`、`map`、`split_clients` 等指令放在 `http {}` 层级；`server` 和 `location` 片段放在对应的 `http {}` 内。
- OpenResty 案例依赖 Lua 模块；`auth_request`、`mirror`、`stub_status`、`slice` 等案例需要确认镜像已编译对应模块，尤其 `slice` 默认不一定编译进 Nginx。
- 为避免把环境凭据带入分享素材，数据库密码、证书内容、内网地址等敏感值均使用占位符或抽象名称。
- 分享时建议把“配置片段”和“请求流转图”放在同一页，把风险点放在下一页作为复盘。

