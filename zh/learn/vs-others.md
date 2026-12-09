---
title: "为什么选择 CryptoPayServer"
description: "将 CryptoPayServer 的自托管多链商户模式与其他支付方案进行对比。"
---

## 与托管支付处理商相比

托管支付处理商代您运营支付基础设施。CryptoPayServer 运行在您自己的基础设施上，并将商户数据存储在您的数据库中。这为您提供了掌控权，但您也需要自行运维 MySQL、备份、TLS、工作进程以及 Blockscan 连接。

## 与钱包应用相比

钱包应用主要用于发送、接收和持有资产。CryptoPayServer 在此基础上增加了商户工作流：商店管理、限时账单、收款请求、拉取支付、付款、报告、团队角色、API 密钥和 Webhook。

## 与单链网关相比

CryptoPayServer 可以为单个商店启用多条区块链，包括 Bitcoin Lightning 和 EVM 网络。其权衡在于运维复杂度：每个启用的网络都需要有效的钱包和可靠的结算扫描。

## CryptoPayServer 不提供的功能

CryptoPayServer 不提供 BitPay API 兼容性、Payjoin、CryptoId 配对、Tor 容器、Eclair 或官方 WooCommerce 插件。Point of Sale、Pay Button 和 Crowdfunding 目前为不可用的测试占位功能。Shopify UI 已停止维护。
