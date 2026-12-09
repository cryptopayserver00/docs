---
title: "自定义 API 集成"
description: "使用店铺 API Key 创建和查询账单，并通过签名 Webhook 确认付款状态。"
---

CryptoPayServer 的店铺 **API Key** 接口主要面向账单和托管场景。其他大多数路由仍需要浏览器会话。结账链接使用独立的**访问令牌（access token）**——切勿将 API Key 发送到浏览器端。

## 已上线的 API Key 路由

| 方法 | 路径 | 所需权限 |
| --- | --- | --- |
| `POST` | `/api/invoice/create_invoice` | 创建账单 (2) |
| `GET` | `/api/invoice/find_invoice_by_order_id` | 查看 / 创建 / 修改账单 (1\|2\|3) |
| `POST` | `/api/invoice/release_invoice_escrow` | 修改账单 (3) |
| `POST` | `/api/invoice/refund_invoice_escrow` | 修改账单 (3) |
| `POST` | `/api/invoice/create_deposit_sweep_job` | 修改账单 (3) |
| `GET` | `/api/invoice/find_escrow_reconciliation` | 查看 / 创建 / 修改账单 (1\|2\|3) |

业务失败通常返回 HTTP `200` 且 `result: false`。认证失败返回 `401` / `403`；触发速率限制返回 `429`。

## 1. 准备店铺

连接钱包、在支付设置中启用一条链，并确认店铺可以在控制台创建账单。随后创建一个店铺 API Key，并授予以下权限：

- **创建账单（Create an invoice）** — 创建账单所必需
- **查看账单（View invoices）** — 建议授予，以便后端按 `order_id` 轮询状态
- **修改账单（Modify invoices）** — 托管释放、退款和 CREATE2 归集任务所必需

仅从你的后端服务通过 `X-API-Key` 请求头发送该密钥。

## 2. 创建账单

在创建账单前立即获取当前汇率。服务端会根据店铺的价格来源校验提交的 `rate` 和 `crypto_amount`。

```bash
curl -X POST "https://pay.example.com/api/invoice/create_invoice" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: cps_your_store_key" \
  -d '{
    "store_id": 1,
    "chain_id": 1,
    "network": 1,
    "amount": "10.00",
    "currency": "USD",
    "crypto": "ETH",
    "crypto_amount": "0.003",
    "rate": "3333.33",
    "description": "Order 1042",
    "buyer_email": "buyer@example.com",
    "metadata": "{\"orderId\":\"1042\"}",
    "notification_url": "https://merchant.example.com/webhooks/cryptopay",
    "show_btc_ln": 2,
    "show_btc_url": 1
  }'
```

对于 Tron USDT TRC20，请使用店铺的 Tron `chain_id`（`6`）、`crypto: "USDT"`，以及 6 位小数精度。详见 [Tron](/zh/getting-started/wallet-setup/tron)。

`network` 使用 `1` 表示主网，`2` 表示测试网。所选的链和网络必须已在店铺支付设置中处于启用状态。

成功响应包含以下字段：

```json
{
  "result": true,
  "data": {
    "orderId": "…",
    "accessToken": "…"
  }
}
```

使用 `orderId` 和 `accessToken` 构造公开账单资源链接。切勿在浏览器代码中暴露 API Key。

## 3. 按订单 ID 查询账单

```bash
curl -G "https://pay.example.com/api/invoice/find_invoice_by_order_id" \
  -H "X-API-Key: cps_your_store_key" \
  --data-urlencode "store_id=1" \
  --data-urlencode "order_id=1042"
```

成功响应包含 `orderStatus`、金额、`destinationAddress`、结算字段（若已存在：`hash`、`fromAddress`、`toAddress`、`blockTimestamp`），以及用于公开结账链接的新鲜 `accessToken`。

可在收到 Webhook 后使用此接口进行对账，或在遗漏 Webhook 时进行补偿查询。建议优先使用 Webhook 获取近实时更新，并配合查询接口做幂等确认。

## 4. 验证 Webhook

建议优先在店铺 Webhook 设置中配置事件推送。如果你同时在账单上设置了 `notification_url`，请将其视为单笔账单的回调目标，并以相同方式验证签名。

```js
import crypto from "node:crypto";

function verify(rawBody, timestamp, signature, secret) {
  const expected = crypto
    .createHmac("sha256", secret)
    .update(`${timestamp}.${rawBody}`)
    .digest("hex");
  const left = Buffer.from(signature, "hex");
  const right = Buffer.from(expected, "hex");
  return left.length === right.length && crypto.timingSafeEqual(left, right);
}
```

请使用原始请求体（raw body）配合 `X-CryptoPay-Timestamp` 和 `X-CryptoPay-Signature` 进行校验。拒绝过期请求、安全处理重复事件，并仅在验证签名和预期账单状态后更新商户订单。

账单和托管事件包括 `invoice.settled`、`invoice.expired`、`escrow.held`、`escrow.released`、`split.completed`、`refund.completed`、`escrow.refunded` 和 `payout.completed`。详见 [Webhooks](/zh/features/webhooks) 和 [托管](/zh/features/escrow)。

## 5. 释放或退还托管资金

当店铺启用托管时，结算后会进入 `escrow.held` 状态，随后可在预订确认后调用释放接口（默认通过 `platform_fee_bps` 按 20/80 分账）：

```bash
curl -X POST "https://pay.example.com/api/invoice/release_invoice_escrow" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: cps_your_store_key" \
  -d '{
    "store_id": 1,
    "order_id": 1042,
    "release_id": "booking-confirm-1042",
    "beneficiary_address": "TSchool…"
  }'
```

在释放前取消订单时，请传入幂等的 `refund_id`（省略 `crypto_amount` 表示全额退款，或传入部分金额）：

```bash
curl -X POST "https://pay.example.com/api/invoice/refund_invoice_escrow" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: cps_your_store_key" \
  -d '{
    "store_id": 1,
    "order_id": 1042,
    "refund_id": "cancel-1042",
    "refund_address": "TBuyer…",
    "create_payout": true
  }'
```

执行释放或退款需要 API Key 具备**修改账单（Modify invoices）**权限。运营事件发生后，可使用 `GET /api/invoice/find_escrow_reconciliation` 拉取单个 `order_id` 的完整「充值 → 归集 → 分账/退款 → 付款」链路记录。

当店铺使用 `deposit_mode=create2` 时，CREATE2 充值运维可通过 `POST /api/invoice/create_deposit_sweep_job` 将归集任务加入队列。详见 [CREATE2 充值](/zh/features/create2-deposits)。

可在 **Settings → Webhooks** 中监控推送状态（历史记录、详情、手动重试）。详见 [Webhooks](/zh/features/webhooks)。

<Note>
API Key 是店铺级凭据。CryptoPayServer 不提供 Greenfield 或 BitPay API 兼容性。界面中未在上文列出的其他权限复选框尚未接入已上线的 API Key 路由——请仅授予你的集成实际需要的权限。
</Note>
