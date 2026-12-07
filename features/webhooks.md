---
title: "Webhooks"
description: "Receive, verify, and monitor signed CryptoPayServer events."
---

Configure store webhooks to notify your backend when invoice state changes. CryptoPayServer sends JSON with an event name, creation time, and event data.

## Request headers

- `X-CryptoPay-Event`: event name
- `X-CryptoPay-Timestamp`: Unix timestamp used in the signature
- `X-CryptoPay-Signature`: lowercase hex HMAC-SHA256 signature
- `User-Agent: CryptoPayServer-Webhook/1.0`

The signed message is the exact timestamp, a period, and the exact raw HTTP body:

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
Read the raw body before JSON parsing. Re-serializing JSON can change bytes and invalidate the signature. Also reject stale timestamps and make event processing idempotent.
</Warning>

## Delivery history

Under **Settings → Webhooks**, CryptoPayServer shows **delivery history** for the store:

- Status: pending / delivered / failed
- Attempts, last error, next retry time
- **Details** dialog with a payload preview (secrets excluded)
- Manual **Retry** for failed or pending rows

When automatic redelivery is enabled, failed deliveries are persisted and retried with backoff (schedule worker), up to five attempts by default. Your endpoint must return a `2xx` response to count as delivered. Manual retry from the UI can re-attempt a row even after the automatic attempt budget.

## Envelope

Every delivery uses the same envelope:

```json
{
  "event": "invoice.settled",
  "created_at": 1710000000,
  "data": { }
}
```

`X-CryptoPay-Event` matches the `event` field. **Store webhook** deliveries sign the full raw body with the webhook secret. Per-invoice `notification_url` callbacks use the same envelope and event names but are best treated as a convenience ping—prefer store webhook settings with signature verification in production.

## Supported events

| Event | When it fires |
| --- | --- |
| `invoice.settled` | On-chain or Lightning settlement marks the invoice settled |
| `invoice.expired` | The schedule worker expires a still-processing invoice past `expiration_at` |
| `escrow.held` | Store escrow is enabled and the settled invoice enters Held |
| `escrow.released` | Escrow release API succeeds |
| `split.completed` | Platform/beneficiary split amounts are recorded on release |
| `refund.completed` | Each successful escrow refund call (partial or full) |
| `escrow.refunded` | Escrow is fully refunded (`escrow_status` → `refunded`) |
| `payout.completed` | An escrow platform / beneficiary / refund payout reaches Completed |
| `webhook.test` | Manual test from the store webhook UI (payload is a ping, not an invoice) |

Invoice `data` fields (settled and expired share this shape; settlement fields may be absent on expiry):

| Field | Notes |
| --- | --- |
| `order_id` | Invoice id used in the dashboard and APIs |
| `currency`, `amount`, `crypto`, `crypto_amount`, `rate` | Fiat and crypto amounts from the invoice |
| `chain_id`, `network` | `network` is `1` mainnet / `2` testnet |
| `order_status` | Current invoice status string |
| `destination_address` | Payment destination shown on the invoice |
| `paid` | Payment flag when present |
| `metadata` | Merchant metadata string when set at create time |
| `hash`, `from_address`, `to_address`, `block_timestamp` | Present after on-chain settlement when known |
| `lightning_invoice`, `lightning_url` | Present for Lightning invoices when set |

Process events idempotently by `(event, order_id)` (and `hash` when present). Do not treat webhook delivery as the only source of truth—confirm with [invoice lookup](/integrations/custom-integration) when needed.
