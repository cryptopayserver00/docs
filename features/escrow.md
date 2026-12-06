---
title: "Escrow and split"
description: "Hold settled invoice funds until confirmation, then split platform and beneficiary payouts or refund."
---

Escrow is an **application-level** hold on top of invoice settlement. It works with **fixed store deposit addresses** and with **[CREATE2 per-invoice deposits](/features/create2-deposits)**.

## Lifecycle

| `escrow_status` | Meaning |
| --- | --- |
| `none` | Escrow disabled for the store, or not yet applicable |
| `held` | Invoice is settled (`order_status=Settled`) and waiting for release or refund |
| `released` | Booking confirmed; split amounts recorded; optional payout rows created |
| `refunded` | Fully refunded while held (partial refunds keep status `held` until remaining is zero) |

`order_status` stays `Settled` after payment. Escrow is orthogonal so existing invoice UIs and reports keep working.

```text
Processing → Settled → (if escrow enabled) Held → Released
                                         ↘ partial refund(s) → Held
                                         ↘ full refund → Refunded
```

## Store settings

Open **Store settings → Escrow**:

- Enable escrow
- Deposit mode: `fixed` or `create2` (Tron CREATE2 requires factory addresses)
- Platform fee in basis points (2000 = 20% platform / 80% beneficiary)
- Platform payout address
- Allow payouts before release (when off, blocks non-escrow payouts tied to a held invoice order)
- Beneficiary allowlist (+ optional enforce on create/release)
- Emergency pause for escrow payouts
- Auto-sweep CREATE2 deposits (EOA treasury only; cron broadcasts deploy + sweep)
- CREATE2 factory / implementation / treasury addresses

## API

Grant the store API key **Modify invoices** for release/refund, plus **Create** / **View** as needed.

### Release (idempotent, 20/80 split)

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

Reuse the same `release_id` for safe retries. When `create_payouts` is true, CryptoPayServer creates two payouts in **Awaiting Payment** (`EscrowPlatform` and `EscrowBeneficiary`) for the wallet Send or Tron multisig flow.

Optional body fields:

| Field | Meaning |
| --- | --- |
| `platform_fee_bps` | Override hold snapshot for this release (0–10000) |
| `platform_address` | Override store platform address |
| `queue_sweep` | Default true — for CREATE2 invoices, queue a deposit sweep job after release |

Split uses **remaining** crypto after any partial refunds (`crypto_amount − refunded_crypto_amount`).

### Refund (held only, idempotent, partial OK)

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

| Field | Meaning |
| --- | --- |
| `refund_id` | **Required** idempotency key (unique per store) |
| `crypto_amount` | Optional; omit to refund the full remaining amount |
| `create_payout` | Default false; when true, creates an `EscrowRefund` payout |

Partial refunds keep `escrow_status=held` and accumulate `refunded_crypto_amount`. A refund that exhausts the remaining amount sets `refunded`.

### Post-release refund

After release, pass `allow_post_release: 1` to record a clawback against the released split (`phase=post_release`). Status stays `released`; an `EscrowRefund` payout is required. See [Post-release refunds](/features/post-release-refunds).

If the buyer must supply an address later (held path), set `create_payout: false` and use a [Pull Payment](/features/pull-payments/refunds) claim flow instead.

### Reconciliation

```bash
curl -s "https://pay.example.com/api/invoice/find_escrow_reconciliation?store_id=1&order_id=1042" \
  -H "X-API-Key: cps_your_store_key"
```

Returns deposit → sweep jobs → release/refund → escrow payouts / multisig proposals → invoice events for one `order_id`. See the [ops runbook](/deployment/escrow-ops-runbook).

## Webhooks

| Event | When |
| --- | --- |
| `invoice.settled` | Payment settled |
| `escrow.held` | Escrow enabled and hold applied |
| `escrow.released` | Release succeeded |
| `split.completed` | Split amounts recorded (same release) |
| `refund.completed` | Each successful refund API call (partial or full) |
| `escrow.refunded` | Escrow fully refunded (status → `refunded`) |
| `payout.completed` | An escrow-related payout reaches Completed (platform / beneficiary / refund) |

Payloads reuse the invoice webhook `data` shape, including escrow fields when present. `payout.completed` also includes `payout_id`, `payout_source_type`, and `payout_tx`. See [Webhooks](/features/webhooks).

<Note>
Fixed-address escrow does not freeze coins in a smart contract by itself. CREATE2 deposits isolate funds per invoice; release queues a sweep job. EOA treasuries can broadcast via **Broadcast CREATE2 sweep** or Auto-sweep cron; multisig treasuries use **Propose multisig sweep** (Account Permission sign → broadcast) on the invoice Escrow panel.
</Note>
