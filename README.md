# Nginx / OpenResty 分享案例

这是一个面向 GitHub Pages 的 Nginx / OpenResty 技术分享项目，使用 10 个可运行案例组织内容，适合用于技术分享、团队培训和配置复盘。

当前推荐按 40 分钟进行分享：案例 1～7 建立 Nginx 网关基础，案例 8～10 介绍 OpenResty/Lua 的动态能力。

在线阅读入口：打开仓库发布后的 GitHub Pages 首页即可按主题浏览全部内容。

## 内容导航

- [分享目录与运行约定](00_分享目录与项目画像.md)：查看 10 个案例的顺序、前置条件和项目映射。
- [案例 1：Nginx 的优点](cases/01-nginx-overview.md)
- [案例 2：静态文件服务](cases/02-static-files.md)
- [案例 3：静态文件与接口反向代理](cases/03-reverse-proxy.md)
- [案例 4：反向代理处理 AJAX CORS](cases/04-cors.md)
- [案例 5：Cookie 转换为 Token](cases/05-cookie-to-token.md)
- [案例 6：`location` 模式与匹配优先级](cases/06-location-priority.md)
- [案例 7：负载均衡与故障转移](cases/07-load-balancing.md)
- [案例 8：OpenResty Lua Hello World](cases/08-lua-hello.md)
- [案例 9：Lua 查询 MySQL](cases/09-lua-mysql.md)
- [案例 10：Lua + Redis 用户身份鉴权](cases/10-lua-redis-auth.md)

所有 Nginx/OpenResty 配置案例都使用完整配置格式；数据库、Redis 和后端服务属于外部运行依赖，具体前置条件写在对应案例中。

## 阅读约定

- 案例 2～7 是完整 `nginx.conf`，案例 8～10 是完整 OpenResty 配置；不需要再拼接隐藏的 `events`、`http` 或 `server` 片段。
- 静态目录统一使用示例路径 `/srv/demo/site` 和 `/srv/demo/assets`；运行前准备对应目录或修改为实际路径。
- 代理案例默认使用 `127.0.0.1:3000`，负载均衡案例使用 `3001`、`3002`、`3003`；端口没有后端监听时，配置仍可通过语法检查，但访问会失败。
- 案例 9 需要 `lua-resty-mysql` 和 MySQL；案例 10 需要 `lua-resty-redis` 和 Redis，依赖安装命令写在案例页面中。
- 示例密码、数据库地址和 Token 只用于演示，实际项目应改为环境配置或密钥管理。

## 本地预览

安装 Ruby 和 Bundler 后，在项目根目录执行：

```bash
bundle install
bundle exec jekyll serve
```

然后访问 `http://127.0.0.1:4000`。

## GitHub Pages 发布

项目已包含 `.github/workflows/pages.yml`。将仓库推送到 GitHub 后，在仓库的 **Settings → Pages → Build and deployment** 中选择 **GitHub Actions**，之后推送到工作流配置的 `pages` 分支即可自动构建和发布。

