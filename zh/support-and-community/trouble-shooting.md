---
title: "故障排查"
description: "诊断 Docker、MySQL、Worker 和 Blockscan 的常见故障。"
---

## 应用未能进入健康状态

调用 `GET /api/health` 并检查应用日志。返回 `503` 通常表示 MySQL 不可用。请检查 `DATABASE_URL`、Compose 网络内的 DNS 解析、MySQL 凭据以及数据库迁移是否已完成。

## MySQL 拒绝连接

确认数据库名、用户名和密码在 MySQL 容器与 `DATABASE_URL` 中完全一致。在容器内部访问时，请使用 Compose 服务名 `db`，而不是 `localhost`。

## 账单一直停留在处理中（processing）

检查定时任务 Worker 是否已通过 `ENABLE_SCHEDULE_WORKER=true` 启动、`SCHEDULE_BASE_URL` 是否能连通应用，以及应用与 Worker 是否共享相同的 `CRON_SECRET`。随后查看 Worker 日志。

## 链上支付未被检测到

设置 `BLOCKSCAN_BASE_URL` 和 `BLOCKSCAN_API_TOKEN`，然后重启应用和 Worker。确认该 URL 在容器内可访问，且令牌与节点配置一致。未配置 URL 时，健康检查接口会将 Blockscan 报告为 `skipped`。

## Webhook 推送失败

请使用公网 HTTPS URL、快速返回 `2xx` 状态码，并查看 Webhook 推送记录。系统不会跟随重定向。请确认你的接收端使用完全一致的原始请求体（raw body）验证签名。

## 浏览器登录或 CSRF 错误

确保 `APP_BASE_URL` 与允许的来源（allowed origins）和用户实际访问的 URL 一致。`localhost` 与 `127.0.0.1` 属于不同的源（origin）。

如问题仍未解决，请收集脱敏后的日志并提交 [GitHub Issue](https://github.com/cryptopayserver00/cryptopayserver/issues)。
