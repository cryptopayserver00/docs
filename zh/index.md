---
title: "CryptoPayServer 文档"
sidebarTitle: "概览"
description: "运行您自己的多链支付网关，支持商店、账单、付款和支付自动化。"
mode: "wide"
---

CryptoPayServer 是一个开源、自托管的商户支付网关。创建商店、连接非托管钱包、签发多链账单、跟踪结算状态，并通过 API 密钥和签名 Webhook 实现履约自动化。

<CardGroup cols={2}>
  <Card
    title="快速开始"
    icon="rocket"
    href="/zh/getting-started/register-account"
    arrow="true"
  >
    注册账户、创建商店、连接钱包并签发您的第一张账单。
  </Card>
  <Card
    title="API 参考"
    icon="terminal"
    href="/zh/api-reference/overview"
    arrow="true"
  >
    使用 `X-API-Key` 集成结账账单、付款和签名 Webhook。
  </Card>
  <Card
    title="商店插件"
    icon="puzzle-piece"
    href="/zh/plugins/index"
    arrow="true"
  >
    为您的商店启用 Shopify、Point of Sale、Pay Button 和 Crowdfunding 插件。
  </Card>
  <Card
    title="自托管部署"
    icon="server"
    href="/zh/deployment/self-hosting"
    arrow="true"
  >
    使用 Docker Compose 在您自己的基础设施上部署应用、定时任务工作进程和 MySQL 8。
  </Card>
</CardGroup>

## 核心功能

<CardGroup cols={3}>
  <Card title="账单与结账" icon="file-invoice-dollar" href="/zh/features/invoices">
    托管结账页面、过期规则以及自动链上支付匹配。
  </Card>
  <Card title="拉取支付与付款" icon="money-bill-transfer" href="/zh/features/payouts">
    直接从商店钱包审批退款、定时拨款和批量付款。
  </Card>
  <Card title="托管与 Webhook" icon="shield-check" href="/zh/features/escrow">
    内置托管流程、CREATE2 充值地址以及 HMAC 签名 Webhook 推送。
  </Card>
</CardGroup>

## 支持的支付网络

CryptoPayServer 支持 **Bitcoin**（链上和 **Lightning Network**）、**Litecoin**、**Bitcoin Cash**、**XRP**、**TON**、**Tron**、**Solana**、**Ethereum**、**BSC**、**Arbitrum**、**Arbitrum Nova**、**Avalanche**、**Polygon**、**Base** 和 **Optimism** —— 每个商店均可独立支持主网和测试网。

<Note>
  CryptoPayServer 是一个商户支付网关，而非投资组合追踪器、交易所、托管机构或长期持币钱包应用。
</Note>
