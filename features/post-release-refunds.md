---
title: "Post-release refunds"
description: "Refund policy after escrow release — treasury payout clawback without reversing released status."
---

After **release**, CryptoPayServer has already recorded the platform / beneficiary split and usually queued CREATE2 sweep + payouts. Funds may sit in the CREATE2 deposit, the treasury, or already be paid out.

## Policy

| Rule | Detail |
| --- | --- |
| Status | `escrow_status` stays **`released`** (not rolled back to `held` / `refunded`) |
| Ledger | Rows in `invoice_escrow_refunds` with `phase=post_release` |
| Cap | Sum of post-release refunds ≤ `platform_crypto_amount + beneficiary_crypto_amount` |
| Payout | Always creates an **`EscrowRefund`** Awaiting Payment row (treasury → buyer) |
| Split payouts | On a **full** post-release refund, unpaid `EscrowPlatform` / `EscrowBeneficiary` rows in Awaiting Approval / Awaiting Payment are **Cancelled** |
| Already sent | Completed platform/beneficiary payouts are **not** reversed on-chain — ops must claw back off-band or accept treasury shortfall |

Held-path refunds (`phase=held`) are unchanged and remain the preferred cancel path **before** release.

## API

```bash
curl -X POST "https://pay.example.com/api/invoice/refund_invoice_escrow" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: cps_your_store_key" \
  -d '{
    "store_id": 1,
    "order_id": 1042,
    "refund_id": "post-cancel-1042",
    "allow_post_release": 1,
    "create_payout": 1,
    "refund_address": "TBuyer…",
    "crypto_amount": "50"
  }'
```

| Field | Meaning |
| --- | --- |
| `allow_post_release` | **Required** (`1`/`true`) when `escrow_status=released` |
| `create_payout` | Required for post-release (defaults on when omitted with allow flag in UI) |
| `cancel_unpaid_split_payouts` | Default true on full clawback; set `2`/`false` to leave pending split payouts |

Response includes `phase: "post_release"`. Webhook `refund.completed` still fires; `escrow.refunded` does **not** (status stays released).

## Ops checklist

1. Confirm CREATE2 sweep completed (or deposit still holds funds) via reconciliation.
2. Cancel or pause further beneficiary/platform sends if partial clawback.
3. Post-release refund API → send the EscrowRefund payout (EOA / multisig).
4. If platform/beneficiary already completed on-chain, reconcile treasury manually.

See also [Escrow](/features/escrow) and the [ops runbook](/deployment/escrow-ops-runbook).
