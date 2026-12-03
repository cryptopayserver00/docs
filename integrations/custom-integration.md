---
title: "Custom API integration"
description: "Create invoices with a store API key and confirm payment through signed webhooks."
---

CryptoPayServer's primary API-key workflow is invoice creation.

## 1. Prepare the store

Connect a wallet, enable a chain in payment settings, and confirm the store can create a dashboard invoice. Then create a store API key with the **Create invoice** permission. Send it only from your backend in the `X-API-Key` header.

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

## 3. Verify webhooks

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

See [Webhooks](/features/webhooks) for header details and retry behavior.

<Note>
API keys are store-scoped credentials. CryptoPayServer does not provide Greenfield or BitPay API compatibility, and most other routes still require a browser session.
</Note>
