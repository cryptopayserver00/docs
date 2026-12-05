---
title: "Escrow ops runbook"
description: "Nile drill, mainnet checklist, energy, multisig rotation, and emergency pause for escrow + CREATE2 + Tron multisig."
---

This runbook covers CryptoPayServer escrow with CREATE2 deposits and Tron Account Permission payouts. Chain broadcast of `deployDeposit` / `sweepToken` and Automated Crypto Sender remain **semi-manual** — the app queues jobs and proposals; operators (or a future executor) broadcast.

## Nile end-to-end drill

1. **Store setup** — Enable escrow; set `platform_fee_bps=2000`; paste platform address; optionally enforce beneficiary allowlist with one Nile test school address; enable emergency pause off.
2. **CREATE2** — Preview + confirm deploy on Nile (or paste factory / implementation / treasury). Switch deposit mode to `create2`.
3. **Payout mode** — Settings → Payout → Tron → Multisig (permission id, threshold, signer checklist) or keep EOA for a simpler drill.
4. **Invoice** — Create invoice with `beneficiary_address` on the allowlist; confirm `deposit_mode=create2` and a predicted address.
5. **Pay** — Send Nile USDT to the deposit address; wait for settle → `escrow.held`.
6. **Release** — `POST /api/invoice/release_invoice_escrow` with `release_id`; expect `escrow.released` + `split.completed`, two Awaiting Payment payouts, and a `deposit_sweep_jobs` row.
7. **Sweep** — From treasury, `deployDeposit(salt)` if needed, then `sweepToken` to treasury (manual / multisig).
8. **Pay out** — EOA Send or Propose multisig → sign → broadcast for platform and beneficiary.
9. **Refund path** — On a second held invoice, `POST .../refund_invoice_escrow` with `refund_id` (partial then full); check `refund.completed` / `escrow.refunded`.
10. **Reconcile** — `GET /api/invoice/find_escrow_reconciliation?store_id=&order_id=` and confirm deposit → sweep → split/refund → payout txs.

## Mainnet small-amount checklist

- [ ] `DISABLE_PUBLIC_REGISTRATION=true` (or equivalent) and CSRF / cookie secrets set
- [ ] `yarn validate:env` and `yarn secrets:audit-api-keys` clean
- [ ] Escrow settings: fee bps, platform address, allowlist enforced for production schools
- [ ] CREATE2 addresses verified against on-chain `DepositFactory.predictDeposit`
- [ ] Tron energy / TRX funded for deploy + TRC20 sweeps + payouts
- [ ] Multisig Account Permission tested with threshold ≥ 2
- [ ] Webhooks subscribed: `escrow.*`, `split.completed`, `refund.completed`, `payout.completed`
- [ ] One Nile full drill recorded; then one mainnet invoice ≤ agreed test amount
- [ ] Emergency pause toggle known to on-call; API keys scoped (Modify invoices only where needed)

## Energy and bandwidth (Tron)

- Keep the **treasury** and **hot wallet / multisig** funded with TRX for energy or rental.
- CREATE2: budget energy for `DepositReceiver` + `DepositFactory` deploy once per network, then per-invoice `deployDeposit` + `sweepToken`.
- Payouts: USDT TRC20 transfers need energy; failed sends usually mean empty energy, not wrong amounts.

## Multisig signer change

1. Update on-chain Account Permission (authoritative).
2. Update Settings → Payout → Multisig threshold / signer checklist (UI only).
3. Do not broadcast half-signed proposals after permission changes — cancel or rebuild proposals.
4. Rotate any store API keys that were shared during the change window if needed.

## Emergency pause

Use **Store settings → Escrow → Emergency pause escrow payouts**:

- Blocks **release** (no new split payouts)
- Blocks **escrow payout** In Progress / Completed transitions (platform / beneficiary / refund)
- Does **not** stop invoice creation or settlement holds
- Clear the toggle after the incident; reconcile open proposals manually

Also useful: disable escrow (`enabled=off`) for new holds; leave Automated Crypto Sender as skeleton (it never broadcasts).

## Salt and allowlist

- Salt = `keccak256(storeId, orderId)`; `order_id` is globally unique and `deposit_salt` has a unique index.
- Never reuse merchant `order_id` values.
- With allowlist enforced, create + release reject unknown beneficiary addresses.

## Reconciliation

```bash
curl -s "https://pay.example.com/api/invoice/find_escrow_reconciliation?store_id=1&order_id=1042" \
  -H "X-API-Key: cps_your_store_key"
```

Returns deposit, sweep jobs, release/refund amounts, escrow payouts, multisig proposals, and invoice events on one object.
