---
title: "Custom API integration"
description: "Create and look up invoices with a store API key and confirm payment through signed webhooks."
---

CryptoPayServer's store **API key** surface is invoice- and escrow-focused. Most other routes still require a browser session. Checkout links use a separate **access token**—do not send API keys to browsers.

## Live API-key routes

| Method | Path | Permission |
| --- | --- | --- |
| `POST` | `/api/invoice/create_invoice` | Create an invoice (2) |
| `GET` | `/api/invoice/find_invoice_by_order_id` | View / Create / Modify invoices (1\|2\|3) |
| `POST` | `/api/invoice/release_invoice_escrow` | Modify invoices (3) |
| `POST` | `/api/invoice/refund_invoice_escrow` | Modify invoices (3) |
| `POST` | `/api/invoice/create_deposit_sweep_job` | Modify invoices (3) |
| `GET` | `/api/invoice/find_escrow_reconciliation` | View / Create / Modify invoices (1\|2\|3) |

Business failures often return HTTP `200` with `result: false`. Auth failures use `401` / `403`; rate limits use `429`.

## 1. Prepare the store

Connect a wallet, enable a chain in payment settings, and confirm the store can create a dashboard invoice. Then create a store API key with:

- **Create an invoice** — required to create invoices
- **View invoices** — recommended so your backend can poll status by `order_id`
- **Modify invoices** — required for escrow release / refund / CREATE2 sweep jobs

Send the key only from your backend in the `X-API-Key` header.

## 2. Create an invoice

Fetch a current rate immediately before creating the invoice. The server validates the submitted `rate` and `crypto_amount` against the store price source.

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

For Tron USDT TRC20, use the store Tron `chain_id` (`6`), `crypto: "USDT"`, and amounts at 6 decimals. See [Tron](/getting-started/wallet-setup/tron).

`network` uses `1` for mainnet and `2` for testnet. The selected chain and network must already have an active store payment setting.

A successful response includes:

```json
{
  "result": true,
  "data": {
    "orderId": "…",
    "accessToken": "…"
  }
}
```

Use `orderId` with `accessToken` for the public invoice resource. Do not expose the API key in browser code.

## 3. Look up an invoice by order id

```bash
curl -G "https://pay.example.com/api/invoice/find_invoice_by_order_id" \
  -H "X-API-Key: cps_your_store_key" \
  --data-urlencode "store_id=1" \
  --data-urlencode "order_id=1042"
```

A successful response includes `orderStatus`, amounts, `destinationAddress`, settlement fields when present (`hash`, `fromAddress`, `toAddress`, `blockTimestamp`), and a fresh `accessToken` for the public checkout link.

Use this endpoint to reconcile after webhooks, or when a webhook was missed. Prefer webhooks for near-real-time updates; use lookup for idempotent confirmation.

## 4. Verify webhooks

Prefer store webhook settings for event delivery. If you also set `notification_url` on the invoice, treat it as a per-invoice callback target and still verify signatures the same way.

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

Use the raw request body with `X-CryptoPay-Timestamp` and `X-CryptoPay-Signature`. Reject stale requests, process duplicate events safely, and update the merchant order only after verifying the signature and expected invoice state.

Invoice and escrow events include `invoice.settled`, `invoice.expired`, `escrow.held`, `escrow.released`, `split.completed`, `refund.completed`, `escrow.refunded`, and `payout.completed`. See [Webhooks](/features/webhooks) and [Escrow](/features/escrow).

## 5. Release or refund escrow

When store escrow is enabled, settle → `escrow.held`, then call release after booking confirmation (20/80 by default via `platform_fee_bps`):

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

Cancel before release with an idempotent `refund_id` (omit `crypto_amount` for a full refund, or pass a partial amount):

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

API keys need the **Modify invoices** permission for release/refund. Use `GET /api/invoice/find_escrow_reconciliation` to pull the deposit → sweep → split/refund → payout chain for a single `order_id` after ops events.

CREATE2 deposit ops can queue a sweep with `POST /api/invoice/create_deposit_sweep_job` when your store uses `deposit_mode=create2`. See [CREATE2 deposits](/features/create2-deposits).

Monitor delivery under **Settings → Webhooks** (history, details, manual retry). See [Webhooks](/features/webhooks).

<Note>
API keys are store-scoped credentials. CryptoPayServer does not provide Greenfield or BitPay API compatibility. Extra permission checkboxes in the UI that are not listed above are not wired to live API-key routes yet—grant only what your integration needs.
</Note>
