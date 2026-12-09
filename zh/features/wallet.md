---
title: "多链钱包"
description: "管理商店收款地址、HD 签名以及 My Assets 资产视图。"
---

每个商店都可以独立生成或导入受支持的钱包凭证并启用相应的支付方式。CryptoPayServer 支持 BTC、LTC、BCH、XRP、TON、Tron、Solana、Ethereum、BSC、Arbitrum、Arbitrum Nova、Avalanche、Polygon、Base、Optimism 以及 Bitcoin Lightning。

## 安全模型

助记词、导入的私钥以及受支持的 Lightning 后端凭证都会使用 `ENCRYPTION_KEY` 加密存储在您的数据库中。请谨慎管理密钥访问权限：丢失该密钥将导致加密数据无法使用，而若该密钥与数据库副本一同泄露，则会暴露钱包机密。

### 仅限 HD 签名

对于助记词（HD）钱包，CryptoPayServer 会在**使用时从加密的助记词中实时派生私钥**。在创建或导入 HD 钱包时，每个地址对应的 `private_key` 字段均保持为空，且所有经过 `resolveSigningKey` 的转账、出款或 Lightning 相关签名路径都不需要该字段。

- **HD 钱包** — 助记词静态加密存储；签名材料在需要时实时派生
- **导入私钥的钱包** — 导入的私钥保持加密存储在地址记录行中（无助记词）

升级后，您可以先进行试运行（dry-run），再执行清理脚本以清除遗留的 HD 地址私钥密文：

```bash
node --env-file=.env scripts/clear-hd-private-keys.mjs
node --env-file=.env scripts/clear-hd-private-keys.mjs --apply
```

敏感操作（查看助记词、导出密钥、修改钱包密码、撤销授权、发起转账）均会写入商店的[审计日志](/zh/features/audit-log)。

## 网络模式

请保持商店的 mainnet/testnet（主网/测试网）设置一致。地址和资金均与特定网络绑定。更改钱包或支付设置后，请务必先创建一笔小额账单进行测试。

## My Assets

在 **Wallets → My Assets** 下，商店钱包会展示余额和近期活动。在 EVM 网络上，还提供以下额外标签页：

| 标签页 | 用途 |
| --- | --- |
| **NFTs** | 所选地址的收藏品（配置 `ALCHEMY_API_KEY` 时使用 Alchemy；否则使用精选回退数据源） |
| **DeFi** | 该地址的只读仓位 / 资产组合提示 |
| **Spending Caps** | ERC-20 授权额度；可通过确认交易撤销授权 |

这些视图旨在帮助操作人员检查收款钱包状态。CryptoPayServer 的定位依然是商户支付网关，而非完整的资产组合或交易产品。
