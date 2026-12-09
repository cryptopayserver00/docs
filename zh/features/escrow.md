---
title: "托管与分账"
description: "在确认前暂存已结算账单资金，随后执行平台与受益人分账出款或退款。"
---

托管（Escrow）是构建在账单结算之上的**应用层**资金暂存机制。它同时支持**固定商店收款地址**以及 **[CREATE2 单账单独立充值地址](/zh/features/create2-deposits)**。

## 生命周期

| `escrow_status` | 含义 |
| --- | --- |
| `none` | 商店未启用托管，或尚未适用 |
| `held` | 账单已结算（`order_status=Settled`），正在等待释放或退款 |
| `released` | 订单已确认；已记录分账金额；已按需创建出款记录 |
| `refunded` | 在暂存期间已全额退款（部分退款会保持 `held` 状态，直到剩余金额归零） |

支付完成后 `order_status` 仍保持为 `Settled`。托管状态与账单状态相互正交，因此现有的账单界面与报表均可继续正常工作。

```text
Processing → Settled → (if escrow enabled) Held → Released
                                         ↘ partial refund(s) → Held
                                         ↘ full refund → Refunded
```

## 商店设置

打开 **Store settings → Escrow**：

- 启用托管（Enable escrow）
- 充值模式：`fixed` 或 `create2`（Tron CREATE2 需要配置工厂合约地址）
- 平台手续费基点（basis points，例如 2000 = 平台 20% / 受益人 80%）
- 平台收款地址
- 允许在释放前出款（关闭时，将阻止与处于 `held` 状态的账单订单关联的非托管出款）
- 受益人白名单（+ 可选在创建/释放时强制校验）
- 托管出款紧急暂停（Emergency pause for escrow payouts）
- 自动归集 CREATE2 充值（仅限 EOA 金库；定时任务自动广播部署 + 归集）
- CREATE2 工厂（factory）/ 实现（implementation）/ 金库（treasury）地址

## API

为商店 API 密钥授予 **Modify invoices** 权限以执行释放/退款，并按需授予 **Create** / **View** 权限。

### 释放（幂等，20/80 分账）

```bash
curl -X POST "https://pay.example.com/api/invoice/release_invoice_escrow" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: cps_your_store_key" \
  -d '{
    "store_id": 1,
    "order_id": 1042,
    "release_id": "booking-confirm-1042",
    "beneficiary_address": "TSchool…",
    "create_payouts": true
  }'
```

安全重试时请复用相同的 `release_id`。当 `create_payouts` 为 `true` 时，CryptoPayServer 会创建两笔状态为 **Awaiting Payment** 的出款记录（`EscrowPlatform` 和 `EscrowBeneficiary`），供钱包 Send 或 Tron 多签流程执行。

可选请求体字段：

| 字段 | 含义 |
| --- | --- |
| `platform_fee_bps` | 覆盖本次释放的暂存费率快照（0–10000） |
| `platform_address` | 覆盖商店默认的平台收款地址 |
| `queue_sweep` | 默认 `true` — 对于 CREATE2 账单，在释放后将充值归集任务加入队列 |

分账金额基于扣除所有部分退款后的**剩余**加密货币金额计算（`crypto_amount − refunded_crypto_amount`）。

### 退款（仅限 held 状态，幂等，支持部分退款）

```bash
curl -X POST "https://pay.example.com/api/invoice/refund_invoice_escrow" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: cps_your_store_key" \
  -d '{
    "store_id": 1,
    "order_id": 1042,
    "refund_id": "cancel-1042-a",
    "crypto_amount": "20",
    "refund_address": "TBuyer…",
    "create_payout": true
  }'
```

| 字段 | 含义 |
| --- | --- |
| `refund_id` | **必填**幂等键（同一商店内唯一） |
| `crypto_amount` | 可选；省略则退还全部剩余金额 |
| `create_payout` | 默认 `false`；为 `true` 时创建一笔 `EscrowRefund` 出款记录 |

部分退款会保持 `escrow_status=held` 并累加 `refunded_crypto_amount`。当退款用尽剩余金额时，状态将更新为 `refunded`。

### 释放后退款

在释放之后，可传入 `allow_post_release: 1` 以针对已释放的分账记录追回（`phase=post_release`）。状态仍保持为 `released`，且必须创建 `EscrowRefund` 出款。详见[释放后退款](/zh/features/post-release-refunds)。

如果买家需要稍后再提供退款地址（在 `held` 路径下），请将 `create_payout` 设为 `false`，并改用[拉取支付](/zh/features/pull-payments/refunds)领取流程。

### 对账

```bash
curl -s "https://pay.example.com/api/invoice/find_escrow_reconciliation?store_id=1&order_id=1042" \
  -H "X-API-Key: cps_your_store_key"
```

返回单个 `order_id` 的完整链路：充值 → 归集任务 → 释放/退款 → 托管出款 / 多签提案 → 账单事件。详见[运维手册](/zh/deployment/escrow-ops-runbook)。

## Webhooks

| 事件 | 触发时机 |
| --- | --- |
| `invoice.settled` | 支付已结算 |
| `escrow.held` | 已启用托管并应用暂存 |
| `escrow.released` | 释放成功 |
| `split.completed` | 已记录分账金额（与释放同步触发） |
| `refund.completed` | 每次退款 API 调用成功（部分或全额） |
| `escrow.refunded` | 托管已全额退款（状态 → `refunded`） |
| `payout.completed` | 托管相关的出款（平台 / 受益人 / 退款）达到 Completed 状态 |

Payload 复用账单 Webhook 的 `data` 结构，并在存在时包含托管字段。`payout.completed` 还会额外包含 `payout_id`、`payout_source_type` 和 `payout_tx`。详见 [Webhooks](/zh/features/webhooks)。

<Note>
固定地址托管本身不会通过智能合约冻结代币。CREATE2 充值可按账单隔离资金，释放时会将归集任务加入队列。EOA 金库可通过 **Broadcast CREATE2 sweep** 或自动归集定时任务广播；多签金库则需在账单的 Escrow 面板中使用 **Propose multisig sweep**（Account Permission 签名 → 广播）。
</Note>
