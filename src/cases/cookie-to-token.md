---
layout: default
title: Cookie 转换为 Token 请求头
permalink: /cases/cookie-to-token/
nav_order: 5
---

# 将 Cookie 转换为 Token 请求头

假设浏览器携带名为 `session_id` 的 Cookie，而后端需要 `X-Token` 或 `Authorization` 请求头。Nginx 可以在反向代理时完成这个转换，不需要修改 AJAX 请求体。

Nginx 会把 Cookie 中的名称自动映射为变量<br/>
比如 session_id=123456 会自动创建一个变量 $cookie_session_id

## 完整配置

```nginx
# 比较 $cookie_session_id 变量的值，并创建新的变量 $request_token
map $cookie_session_id $request_token {
    # 默认匹配规则，默认返回 $cookie_session_id 值
    default $cookie_session_id; 
    # 如果 $cookie_session_id 不存在或者为空时，返回空字符串给 $request_token
    "" "";
}

map $cookie_session_id $authorization_header {
    default "Bearer $cookie_session_id";
    "" "";
}

server {
    listen 8080;
    server_name _;
    root /data/demo/site;

    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;

    location /api/ {
        # 新增自定义 http 头信息
        proxy_set_header X-Token $request_token;
        proxy_set_header Authorization $authorization_header;

        proxy_pass http://127.0.0.1:3000/;
    }

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

## 技巧

- `$cookie_session_id` 是 Nginx 读取 Cookie 的内容自动生成的变量
