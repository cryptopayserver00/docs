---
title: "Tron"
description: "为 CryptoPayServer 商店启用 Tron TRX 和 USDT TRC20 支付。"
---

在 CryptoPayServer 中使用 Tron 接受 Tron 上的 **TRX** 和 **USDT (TRC20)**（以及启用时的 USDC）支付。商店会记录收款目标地址，调度工作进程（schedule worker）使用 Blockscan 检测链上结算。

## 支持的资产

| 资产 | 类型 | 说明 |
| --- | --- | --- |
| TRX | 原生代币 | 主币；在销毁时也用于支付带宽 / 能量 |
| USDT | TRC20 | 主网合约 `TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t` |
| USDC | TRC20 | 可选；开具发票前请确认商店已列出该资产 |

Nile 测试网使用不同的 TRC20 合约地址。请始终确保发票的 `network`（`1` 为主网 / `2` 为测试网）与您使用的钱包和区块浏览器匹配。

<Steps>
  <Step title="选择网络">
    打开您的商店，选择主网（mainnet）用于生产环境，或选择测试网（testnet）用于 Tron Nile 测试。
  </Step>
  <Step title="添加钱包">
    在商店钱包区域中，生成一个 Tron 钱包，或导入受支持的仅用于测试的助记词或私钥。核对生成的地址。
  </Step>
  <Step title="确认 Blockscan 监控">
    创建 Tron 发票需要为该链启用 Blockscan/节点归集监控。如果钱包界面报告扫描已禁用，请在上线前修复 `BLOCKSCAN_BASE_URL` / API token 和归集配置。
  </Step>
  <Step title="启用支付">
    打开商店的支付设置，启用 Tron，并检查发票过期时间及其他可用的支付选项。
  </Step>
  <Step title="创建测试发票">
    创建一张小额发票，选择 Tron 和 **USDT**（或 TRX），在所选网络上完成支付，并确认工作进程更新了其状态。
  </Step>
</Steps>

## USDT TRC20 运维说明

- TRC20 转账会消耗**能量（Energy）**（以及少量带宽）。请在商店钱包中保留足够的 TRX 用于支付手续费，或质押 / 代理能量，以免转账因意外消耗 TRX 而失败。
- 结算检测依赖于 Blockscan 为所选代币符号（`USDT`、`TRX` 等）索引商店目标地址。
- 通过 API 创建发票时，请使用 Tron 的 `chain_id`（在 CryptoPayServer 商店设置中为 `6`）、`crypto: "USDT"`，以及四舍五入至 USDT 6 位小数的 `crypto_amount`。

<Tip>
地址格式和资金均与特定网络绑定。在分享发票前，请确认商店的主网/测试网模式。切勿将主网 USDT 发送至 Nile 测试网地址。
</Tip>

<Warning>
转出 USDT 同样需要能量或 TRX 销毁预算。在大规模使用前，请先在同一网络上进行小额付款测试。
</Warning>
