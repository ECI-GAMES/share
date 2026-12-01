# Nginx / OpenResty 分享案例

这是一个面向 GitHub Pages 的 Nginx / OpenResty 技术分享项目，首页先介绍 Nginx 的优点与适用边界，再使用 9 个可运行案例组织内容，适合用于技术分享、团队培训和配置复盘。

站点使用 [Cayman](https://github.com/pages-themes/cayman) 主题，以简洁的 GitHub Pages 风格展示案例内容。

当前推荐按 40 分钟进行分享：首页建立 Nginx 网关基础认知，标准 Nginx 案例介绍核心能力，OpenResty/Lua 案例介绍动态能力。

在线阅读入口：打开仓库发布后的 GitHub Pages 首页即可按主题浏览全部内容。

## 内容导航

- [案例：静态文件服务](src/cases/static-files.md)
- [案例：静态文件与接口反向代理](src/cases/reverse-proxy.md)
- [案例：反向代理处理 AJAX CORS](src/cases/cors.md)
- [案例：Cookie 转换为 Token](src/cases/cookie-to-token.md)
- [案例：`location` 模式与匹配优先级](src/cases/location-priority.md)
- [案例：负载均衡与故障转移](src/cases/load-balancing.md)
- [案例：OpenResty Lua Hello World](src/cases/lua-hello.md)
- [案例：Lua 查询 MySQL](src/cases/lua-mysql.md)
- [案例：Lua + Redis 用户身份鉴权](src/cases/lua-redis-auth.md)

所有 Nginx/OpenResty 配置案例都使用完整配置格式；数据库、Redis 和后端服务属于外部运行依赖，具体前置条件写在对应案例中。

## 阅读约定

- 标准 Nginx 案例是完整 `nginx.conf`，OpenResty 案例是完整 OpenResty 配置；不需要再拼接隐藏的 `events`、`http` 或 `server` 片段。
- 静态目录统一使用示例路径 `/srv/demo/site` 和 `/srv/demo/assets`；运行前准备对应目录或修改为实际路径。
- 代理案例默认使用 `127.0.0.1:3000`，负载均衡案例使用 `3001`、`3002`、`3003`；端口没有后端监听时，配置仍可通过语法检查，但访问会失败。
- 案例 9 需要 `lua-resty-mysql` 和 MySQL；案例 10 需要 `lua-resty-redis` 和 Redis，依赖安装命令写在案例页面中。
- 示例密码、数据库地址和 Token 只用于演示，实际项目应改为环境配置或密钥管理。

## 本地预览

使用独立的 Docker 镜像。镜像不包含项目文件，运行时通过挂载外部 Jekyll 目录提供站点内容：

```bash
docker build -t jekyll-runtime:local .
docker run --rm -it -p 4000:4000 -v "${PWD}/src:/site" jekyll-runtime:local
```

其中 `src` 可以替换为任意包含 `_config.yml` 的 Jekyll 站点目录。
然后访问 `http://127.0.0.1:4000`。

如果本机已经安装 Ruby 和 Bundler，也可以直接运行：

安装 Ruby 和 Bundler 后，在项目根目录执行：

```bash
bundle install
bundle exec jekyll serve --source ./src
```

然后访问 `http://127.0.0.1:4000`。

## GitHub Pages 发布

项目已包含 `.github/workflows/pages.yml`。workflow 使用 `src` 作为 Jekyll source，将仓库推送到 GitHub 后，在仓库的 **Settings → Pages → Build and deployment** 中选择 **GitHub Actions**，之后推送到工作流配置的 `pages` 分支即可自动构建和发布。

