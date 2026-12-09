---
title: "系统架构"
description: "了解 CryptoPayServer 的应用层、数据层、Worker 与链上服务边界。"
---

## 核心组件

### Next.js 应用

该应用提供商户控制台 UI、公开结账页面、位于 `/s/{slug}` 的店铺页面以及 `/api` 下的接口路由，负责处理会话、RBAC 权限、API Key、Webhook 以及各类业务流程。

### Prisma 与 MySQL 8

Prisma 负责在 MySQL 中读写店铺、用户、角色、加密钱包数据、账单、付款记录、通知、系统设置以及 Webhook 推送记录。

### 定时任务 Worker

`scripts/schedule-worker.mjs` 使用 `CRON_SECRET` 调用受保护的调度路由，驱动周期性的结算检查与重试任务。仅运行 Web 应用不足以保证可靠的支付处理。

### Blockscan / 节点服务

位于 `BLOCKSCAN_BASE_URL` 的外部服务提供用于结算的链上扫描与价格数据。CryptoPayServer 通过 `BLOCKSCAN_API_TOKEN` 作为服务凭据与其通信。它是一个独立依赖，而非内置链节点。

### 闪电网络后端

比特币闪电网络（Lightning）账单可对接商户自选的 LND、Core Lightning、LNBits、LNDHub、Blink 或 OpenNode 后端。

## 支付流程

1. 商户或 API 客户端创建账单。
2. CryptoPayServer 校验店铺权限与支付设置。
3. 应用持久化账单并返回其公开访问信息。
4. 顾客向链上地址或闪电网络发票付款。
5. Worker 轮询检查 Blockscan 或闪电网络后端。
6. CryptoPayServer 更新状态、财务报表、站内通知并发送签名 Webhook。

## 信任边界

避免在浏览器端暴露 API Key 和钱包密钥。将 MySQL 与 `ENCRYPTION_KEY` 视为彼此独立的敏感资产。使用 `CRON_SECRET` 认证 Worker 流量，使用 API 令牌保护 Blockscan，并在应用前端完成 TLS 终止。
