---
title: "Webhooks"
description: "接收、验证并监控经过签名的 CryptoPayServer 事件。"
---

配置商店 Webhook，以便在账单状态发生变化时通知您的后端服务。CryptoPayServer 会发送包含事件名称、创建时间和事件数据的 JSON 请求。

## 请求头

- `X-CryptoPay-Event`：事件名称
- `X-CryptoPay-Timestamp`：用于计算签名的 Unix 时间戳
- `X-CryptoPay-Signature`：小写十六进制 HMAC-SHA256 签名
- `User-Agent: CryptoPayServer-Webhook/1.0`

参与签名的原始消息由精确的时间戳、一个英文句点以及精确的原始 HTTP 请求体组成：

```text
{timestamp}.{rawBody}
```

```js
import crypto from "node:crypto";

export function verifyCryptoPayWebhook(rawBody, headers, secret) {
  const timestamp = headers["x-cryptopay-timestamp"];
  const received = headers["x-cryptopay-signature"];
  if (!timestamp || !received) return false;

  const expected = crypto
    .createHmac("sha256", secret)
    .update(`${timestamp}.${rawBody}`)
    .digest("hex");

  const a = Buffer.from(received, "hex");
  const b = Buffer.from(expected, "hex");
  return a.length === b.length && crypto.timingSafeEqual(a, b);
}
```

<Warning>
请在解析 JSON 之前读取原始请求体（raw body）。重新序列化 JSON 可能会改变字节内容并导致签名验证失败。同时请拒绝过期的时间戳，并确保事件处理逻辑具备幂等性。
</Warning>

## 投递历史

在 **Settings → Webhooks** 下，CryptoPayServer 会展示该商店的**投递历史**：

- 状态：pending（待处理）/ delivered（已送达）/ failed（失败）
- 尝试次数、最近一次错误、下次重试时间
- **Details** 弹窗，提供 Payload 预览（不含密钥）
- 针对失败或待处理记录的手动 **Retry**（重试）按钮

启用自动重投后，失败的投递会被持久化并通过退避策略重试（由定时 worker 执行），默认最多尝试 5 次。您的接口必须返回 `2xx` 状态码才会被视为送达成功。即使耗尽了自动重试次数，仍可在界面中手动发起重试。

## 信封结构

每次投递都使用相同的 JSON 信封格式：

```json
{
  "event": "invoice.settled",
  "created_at": 1710000000,
  "data": { }
}
```

`X-CryptoPay-Event` 与 `event` 字段一致。**商店 Webhook** 投递会使用 Webhook 密钥对完整的原始请求体进行签名。单张账单的 `notification_url` 回调虽然使用相同的信封结构和事件名称，但仅建议将其视为便捷通知——在生产环境中请优先使用带签名验证的商店 Webhook 配置。

## 支持的事件

| 事件 | 触发时机 |
| --- | --- |
| `invoice.settled` | 链上或 Lightning 结算将账单标记为已结算 |
| `invoice.expired` | 定时 worker 将超过 `expiration_at` 且仍处于处理中的账单标记为过期 |
| `escrow.held` | 商店已启用托管，且已结算的账单进入 Held 状态 |
| `escrow.released` | 托管释放 API 调用成功 |
| `split.completed` | 释放时已记录平台/受益人分账金额 |
| `refund.completed` | 每次托管退款调用成功（部分或全额） |
| `escrow.refunded` | 托管已全额退款（`escrow_status` → `refunded`） |
| `payout.completed` | 托管相关的平台 / 受益人 / 退款出款达到 Completed 状态 |
| `webhook.test` | 从商店 Webhook 界面发起的手动测试（Payload 为测试 ping，而非账单） |

账单 `data` 字段（settled 与 expired 共享此结构；过期事件中可能不包含结算相关字段）：

| 字段 | 说明 |
| --- | --- |
| `order_id` | 控制台和 API 中使用的账单 ID |
| `currency`、`amount`、`crypto`、`crypto_amount`、`rate` | 账单中的法币和加密货币金额及汇率 |
| `chain_id`、`network` | `network` 中 `1` 表示主网 / `2` 表示测试网 |
| `order_status` | 当前账单状态字符串 |
| `destination_address` | 账单上展示的收款地址 |
| `paid` | 支付标记（如存在） |
| `metadata` | 创建账单时设置的商户元数据字符串 |
| `hash`、`from_address`、`to_address`、`block_timestamp` | 链上结算后且已知时提供 |
| `lightning_invoice`、`lightning_url` | Lightning 账单且已设置时提供 |

请按 `(event, order_id)`（以及存在时的 `hash`）进行幂等处理。不要将 Webhook 投递作为唯一数据源——必要时请通过[账单查询](/zh/integrations/custom-integration)进行二次确认。
