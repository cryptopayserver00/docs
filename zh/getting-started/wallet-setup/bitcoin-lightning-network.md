---
title: "Bitcoin Lightning"
description: "连接受支持的闪电网络（Lightning）后端，实现快速 Bitcoin 发票收款。"
---

闪电网络（Lightning）支持按商店单独配置，与链上 Bitcoin 钱包相互独立。CryptoPayServer 支持 LND、Core Lightning、LNBits、LNDHub、Blink 和 OpenNode 后端。

<Steps>
  <Step title="选择后端">
    打开商店的 Lightning 钱包设置并选择您的后端类型。
  </Step>
  <Step title="输入连接凭据">
    提供服务器 URL 以及该后端所需的凭据。CryptoPayServer 会对存储的 Lightning 凭据进行加密。
  </Step>
  <Step title="测试连接">
    在启用 Lightning 之前，使用连接测试功能并解决证书、macaroon、rune、token 或 URL 错误。
  </Step>
  <Step title="创建测试发票">
    创建一张启用了 Lightning 的小额 BTC 发票并支付其 BOLT11 发票。确认工作进程将其标记为已支付。
  </Step>
</Steps>

<Note>
不支持 Eclair。
</Note>
