---
title: "自托管部署"
description: "使用 Docker Compose、MySQL 8、后台 Worker 和 Blockscan 部署 CryptoPayServer。"
---

标准部署通过 Docker Compose 运行 Next.js 应用、定时任务 Worker 和 MySQL 8。应用在容器内监听 `3000` 端口，并映射到宿主机 `8888` 端口。

## 必需配置

请为以下变量生成高强度且彼此独立的随机值：

- `SESSION_SECRET`：用于会话和令牌签名；至少 32 个随机字符。
- `ENCRYPTION_KEY`：用于加密钱包和服务密钥；至少 32 个随机字符。
- `CRON_SECRET`：用于验证 Worker 请求；至少 16 个随机字符。
- `DATABASE_URL`：Prisma 使用的 MySQL 8 连接字符串。
- `APP_BASE_URL`：公网绝对访问地址，例如 `https://pay.example.com`。
- `BLOCKSCAN_BASE_URL`：外部 Blockscan/节点 API 的基础 URL。
- `BLOCKSCAN_API_TOKEN`：该 Blockscan/节点服务接受的认证令牌。

建议优先使用代码仓库中的 `docker-compose.yml`。当前已发布的镜像标签为 `viper00/cryptopayserver:0.0.3`。Compose 中的 MySQL 服务名为 `db`。

```yaml
services:
  app:
    image: viper00/cryptopayserver:0.0.3
    ports:
      - "8888:3000"
    env_file: .env.production
    depends_on:
      db:
        condition: service_healthy

  worker:
    image: viper00/cryptopayserver:0.0.3
    command: node scripts/schedule-worker.mjs
    env_file: .env.production
    environment:
      ENABLE_SCHEDULE_WORKER: "true"
      SCHEDULE_BASE_URL: http://app:3000/api/schedule/
    depends_on:
      app:
        condition: service_healthy

  db:
    image: mysql:8.0
    environment:
      MYSQL_DATABASE: cryptopayserver
      MYSQL_USER: cryptopay
      MYSQL_PASSWORD: change-me
      MYSQL_ROOT_PASSWORD: change-root
```

在 Compose 内部，`DATABASE_URL` 应指向主机名 `db`，而不是 `localhost`。在对外提供生产流量之前，请先运行 Prisma 数据库迁移。在 `8888` 端口前配置 TLS 反向代理；切勿将 MySQL 暴露到公网。

## 验证部署

```bash
curl https://pay.example.com/api/health
```

`database` 状态应为 `up`。配置 Blockscan 后其状态会显示为 `up`；未配置时健康检查接口会将其报告为 `skipped`。同时请检查 Worker 日志并完成一笔小额测试支付。

## 可选配置

- `ALCHEMY_API_KEY`：在 **My Assets** 页面提供更丰富的 NFT 索引（未配置时回退至精选合集）。
- Shopify Admin 凭据在 **Plugins → Shopify** 中保存后会加密存储于数据库——它们不是环境变量。
- 升级 HD 钱包存储后，可选择使用 `scripts/clear-hd-private-keys.mjs` 清理残留的单地址私钥密文（先 dry-run，再加 `--apply`）。详见[多链钱包](/zh/features/wallet)。

## 生产环境检查清单

- 持久化并定期备份 MySQL 数据。
- 单独备份钱包助记词/恢复材料。
- 妥善保管并按文档化的恢复方案轮换密钥。
- 如需密码重置邮件，请配置 SMTP。
- 监控应用、Worker、MySQL、Blockscan 以及 Webhook 推送历史。
- 使用 RBAC 限制账户和付款权限；敏感操作后检查店铺[审计日志](/zh/features/audit-log)。
- 如使用托管 / CREATE2 / Tron 多签，请完成[托管运维手册](/zh/deployment/escrow-ops-runbook)中的 Nile 演练和主网小额检查清单。
