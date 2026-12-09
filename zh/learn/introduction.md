---
title: "简介"
description: "了解 CryptoPayServer 的功能及其在商户支付流程中的定位。"
---

CryptoPayServer 是一个可运行在您自有服务器上的开源支付网关。它为商户提供 Web 控制面板和结账流程，以便跨多条区块链接收加密货币支付。

## 您可以做什么

- 创建拥有独立钱包和支付设置的商店。
- 生成账单和公开结账链接。
- 分享可复用的收款请求（Payment Requests）。
- 提供拉取支付（Pull Payments）并处理付款（EOA、Tron 多签、可选 EOA 自动发送）。
- 查看交易与支付报告。
- 发送签名 Webhook 并在设置中检查推送历史。
- 连接 Shopify、Point of Sale、Pay Button 或 Crowdfunding 插件。
- 为团队成员分配内置或自定义角色，并查看商店审计日志。
- 使用 TOTP 双重认证（2FA）和登录验证码保护账户安全。

钱包助记词和私钥既可以生成也可以导入。密钥在存入 MySQL 之前会使用您的 `ENCRYPTION_KEY` 进行加密。HD 钱包会在使用时派生签名密钥。您仍需自行负责备份、访问控制和安全的密钥管理。

## 结算工作原理

Next.js 应用通过 Prisma 存储商户数据，同时由独立的定时任务工作进程（schedule worker）运行周期性任务。对于链上扫描和价格获取，CryptoPayServer 会调用由 `BLOCKSCAN_BASE_URL` 配置的外部 Blockscan/节点服务。Lightning 账单则使用您配置的 Lightning 后端。

<Warning>
在接受生产环境支付前，请先配置并监控 Blockscan。缺少它时，链上结算、交易历史和测试网水龙头将无法正常运行。
</Warning>
