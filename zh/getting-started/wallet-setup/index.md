---
title: "钱包设置"
description: "为您商店接受的每条区块链连接收款目标地址。"
---

CryptoPayServer 支持生成和导入钱包。您可以导入助记词或私钥，CryptoPayServer 会使用 `ENCRYPTION_KEY` 将密钥加密后存储在您的数据库中。每个商店拥有一个钱包，可为多条区块链派生地址。

对于 **HD（助记词）钱包**，私钥仅在签名时派生，不会按地址单独保存密文。导入私钥的钱包仍会在地址记录中保存加密后的密钥。请参阅[多链钱包](/zh/features/wallet)。

<Warning>
自托管并不能消除密钥管理风险。请离线备份钱包密钥、限制数据库访问、妥善保护 `ENCRYPTION_KEY`，并在接收生产资金前测试恢复流程。
</Warning>

<Steps>
  <Step title="选择网络模式">
    在应用中选择主网（mainnet）或测试网（testnet）。
  </Step>
  <Step title="添加商店钱包">
    生成新的助记词，或导入现有的助记词/私钥。同一商店无法创建第二个钱包。
  </Step>
  <Step title="启用支付设置">
    启用您希望接受的每条区块链，并检查确认数与账单过期设置。
  </Step>
  <Step title="测试支付">
    创建一张小额账单，确认定时任务工作进程能够通过 Blockscan 检测到支付。
  </Step>
</Steps>
