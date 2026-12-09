---
title: "Arbitrum Nova"
description: "为 CryptoPayServer 商店启用 Arbitrum Nova 支付。"
---

在 CryptoPayServer 中使用 Arbitrum Nova 接受 Arbitrum Nova 上的 ETH 支付。商店会记录收款目标地址，调度工作进程（schedule worker）使用 Blockscan 检测链上结算。

<Steps>
  <Step title="选择网络">
    打开您的商店，选择主网（mainnet）以接收真实的 ETH，或选择测试网（testnet）以使用受支持的 Arbitrum Nova 测试网络进行测试。
  </Step>
  <Step title="添加钱包">
    在商店钱包区域中，生成一个 Arbitrum Nova 钱包，或导入受支持的仅用于测试的助记词或私钥。核对生成的地址。
  </Step>
  <Step title="启用支付">
    打开商店的支付设置，启用 Arbitrum Nova，并检查发票过期时间及其他可用的支付选项。
  </Step>
  <Step title="创建测试发票">
    创建一张小额发票，选择 Arbitrum Nova，在所选网络上完成支付，并确认工作进程更新了其状态。
  </Step>
</Steps>

<Tip>
地址格式和资金均与特定网络绑定。在分享发票前，请确认商店的主网/测试网模式。
</Tip>
