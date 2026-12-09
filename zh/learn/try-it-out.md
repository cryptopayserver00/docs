---
title: "动手体验"
description: "在测试网上安全地测试 CryptoPayServer 结账流程。"
---

最安全的评估方式是搭建一个自托管的测试网商店。

<Steps>
  <Step title="部署 CryptoPayServer">
    按照[自托管部署指南](/zh/deployment/self-hosting)进行部署。确认 `GET /api/health` 能够连接 MySQL 且已配置 Blockscan。
  </Step>
  <Step title="创建账户与商店">
    注册、登录并创建一个商店。在连接钱包之前，先选择测试网（testnet）。
  </Step>
  <Step title="连接测试网钱包">
    生成一个钱包，或导入仅用于测试的助记词或私钥。切勿在测试部署中复用生产环境的密钥。
  </Step>
  <Step title="创建小额账单">
    选择已启用的测试网支付方式，创建一张账单并打开其结账链接。
  </Step>
  <Step title="充值并支付">
    对于受支持的测试网络，可使用 `/freecoin` 申请测试币。支付该账单并观察工作进程更新其状态。
  </Step>
</Steps>

<Tip>
使用可访问的 HTTPS 端点测试 Webhook，并在处理事件前验证 `X-CryptoPay-Signature`。
</Tip>
