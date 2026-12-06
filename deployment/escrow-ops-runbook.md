---
title: "Escrow ops runbook"
description: "Nile drill, mainnet checklist, energy, multisig rotation, and emergency pause for escrow + CREATE2 + Tron multisig."
---

This runbook covers CryptoPayServer escrow with CREATE2 deposits and Tron Account Permission payouts. CREATE2 **deployDeposit / sweepToken** can be broadcast from the invoice UI (`execute_deposit_sweep_job`) or via cron when **Auto-sweep** is on and treasury equals the store Tron hot wallet. Multisig treasuries use **Propose multisig sweep** → sign → broadcast on the same panel. Escrow *payouts* can use **Settings → Payout → Enable EOA auto-send** (hot wallet broadcast) or stay manual / multisig.

## Nile end-to-end drill

1. **Store setup** — Enable escrow; set `platform_fee_bps=2000`; paste platform address; optionally enforce beneficiary allowlist with one Nile test school address; enable emergency pause off.
2. **CREATE2** — Preview + confirm deploy on Nile (check **Force redeploy** when upgrading bytecode). Confirm factory uses Tron CREATE2 prefix `0x41`. Switch deposit mode to `create2`. Smoke-test one `deployDeposit` (Broadcast CREATE2 sweep on a tiny invoice) before volume.
3. **Payout mode** — Settings → Payout → Tron → Multisig (permission id, threshold, signer checklist) or keep EOA for a simpler drill.
4. **Invoice** — Create invoice with `beneficiary_address` on the allowlist; confirm `deposit_mode=create2` and a predicted address.
5. **Pay** — Send Nile USDT to the deposit address; wait for settle → `escrow.held`.
6. **Release** — `POST /api/invoice/release_invoice_escrow` with `release_id`; expect `escrow.released` + `split.completed`, two Awaiting Payment payouts, and a `deposit_sweep_jobs` row.
7. **Sweep** — EOA: **Broadcast CREATE2 sweep** (or Auto-sweep). Multisig treasury: **Propose multisig sweep** → sign → broadcast deploy, then propose/sign/broadcast sweep. Confirm `deposit_sweep_jobs.job_status=completed`.
8. **Pay out** — Enable EOA auto-send for hands-off platform/beneficiary sends, or use wallet Send / Propose multisig → sign → broadcast.
9. **Refund path** — On a second held invoice, `POST .../refund_invoice_escrow` with `refund_id` (partial then full); check `refund.completed` / `escrow.refunded`. Optionally drill **post-release refund** on a released invoice (`allow_post_release=1`).
10. **Reconcile** — `GET /api/invoice/find_escrow_reconciliation?store_id=&order_id=` and confirm deposit → sweep → `sweepProposals` → split/refund → payout txs.

## Drill log template

Copy per Nile / mainnet dry-run:

| Field | Value |
| --- | --- |
| Date / operator | |
| Network | Nile / Mainnet |
| store_id / order_id | |
| deposit address / salt | |
| factory / treasury | |
| Payment tx | |
| Release id / escrow.released webhook | |
| Sweep job id / status | |
| Deploy tx / Sweep tx (or multisig proposal ids) | |
| Platform / beneficiary payout txs | |
| Held refund ids (if any) | |
| Post-release refund id (if any) | |
| Reconciliation JSON attached | Y/N |
| Notes / energy issues | |

## Mainnet small-amount checklist

- [ ] `DISABLE_PUBLIC_REGISTRATION=true` (or equivalent) and CSRF / cookie secrets set
- [ ] `yarn validate:env` and `yarn secrets:audit-api-keys` clean
- [ ] Escrow settings: fee bps, platform address, allowlist enforced for production schools
- [ ] CREATE2 addresses verified against on-chain `DepositFactory.predictDeposit`
- [ ] Tron energy / TRX funded for deploy + TRC20 sweeps + payouts
- [ ] Multisig Account Permission tested with threshold ≥ 2
- [ ] Webhooks subscribed: `escrow.*`, `split.completed`, `refund.completed`, `payout.completed`
- [ ] One Nile full drill recorded (use template above); then one mainnet invoice ≤ agreed test amount
- [ ] Contract self-review + [AUDIT_SCOPE.md](../../../cryptopayserver/contracts/AUDIT_SCOPE.md) reviewed; third-party audit status recorded in `contracts/README.md`
- [ ] Emergency pause toggle known to on-call; API keys scoped (Modify invoices only where needed)
- [ ] Post-release refund path understood ([post-release-refunds](/features/post-release-refunds))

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
