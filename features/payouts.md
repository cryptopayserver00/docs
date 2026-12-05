---
title: "Payouts"
description: "Prepare and track outgoing payments from merchant wallets, including Tron multisig proposals."
---

Payouts support merchant-controlled outgoing payments, including claims originating from Pull Payments. Review the destination, chain, amount, and wallet before submission.

## Status flow

| Status | Meaning |
| --- | --- |
| **Awaiting Approval** | Created and waiting for an internal approve step |
| **Awaiting Payment** | Approved (or auto-approved); ready for an on-chain send or multisig propose |
| **In Progress** | A transaction hash is attached, or a multisig proposal is open, while confirmation is verified |
| **Completed** | On-chain send verified and recorded |
| **Cancelled** | Stopped before completion |

Typical manual path today:

1. Create a payout (or accept a Pull Payment claim that creates one).
2. Approve when the status is **Awaiting Approval**.
3. Execute with the store's payout mode (see below).
4. CryptoPayServer verifies the transaction on-chain and moves the payout to **Completed**.

Pull Payment refunds follow the same payout statuses after the recipient claims a destination. See [Refunds](/features/pull-payments/refunds).

## Execution modes

Configure **Payout execution mode** under Settings → Payout (per chain / network).

| Mode | Behavior |
| --- | --- |
| **EOA** (default) | Open the store wallet **Send** flow, broadcast from the encrypted key, attach `tx` |
| **Multisig** (Tron) | **Propose multisig** builds an unsigned transfer under Tron Account Permission, collects signatures, then **Broadcast** |

### Tron Account Permission multisig

1. Set mode to **Multisig**, permission id (usually Active = `2`), signature threshold, and optional signer address checklist.
2. On an **Awaiting Payment** Tron payout, choose **Propose multisig** (uses the store Tron treasury address when `from_address` is omitted).
3. On the Payouts page, open **Tron multisig proposals**, sign with each owner key stored in CryptoPayServer wallets, then **Broadcast** when the threshold is met.
4. Broadcast attaches `tx` and leaves the payout **In Progress** until Blockscan confirms **Completed**.

On-chain Account Permission remains authoritative; the signer checklist in settings is for UI guidance only.

Other chains keep the EOA Send path. Safe / EVM multisig is not wired in this release.

## Automated Crypto Sender

Payout settings expose interval, fee block target, and USD threshold for the Automated Crypto Sender. The schedule job `schedule_payout_auto_send` currently **selects EOA candidates only** (mode = `eoa`, amount ≥ threshold) and does **not** broadcast. Multisig payouts are never auto-sent by this job.

## Operational controls

- Restrict payout access with RBAC (`ManagePayouts`).
- Require an internal approval process for material amounts.
- Test new destination networks with a small transfer.
- Keep transaction identifiers in your accounting records.
- Monitor wallet balances and network fees (on Tron, keep Energy / TRX available for TRC20 sends).

## Extensibility (executors)

Approval and execution stay separate. Integrators should key automation off `payout_status` and the verified `tx` field, not off a specific signing implementation.

- **EOA** — manual Send (live); scheduled auto-send is a selection skeleton only
- **Multisig** — Tron Account Permission propose → sign → broadcast (live)

<Warning>
Blockchain transactions are generally irreversible. CryptoPayServer cannot recover a payout sent to the wrong address or network.
</Warning>
