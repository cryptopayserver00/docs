---
title: "Webhooks"
description: "Receive and verify signed CryptoPayServer events."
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

When automatic redelivery is enabled, failed deliveries are persisted and retried with backoff, up to five attempts. Your endpoint must return a `2xx` response to count as delivered.
