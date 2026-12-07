---
title: "Audit log"
description: "Review store-scoped records of sensitive wallet, payout, and access changes."
---

The store **Audit log** records high-impact operator actions so you can answer who changed what and when. Open it under **Settings → Team & access → Audit log**.

## What is recorded

| Category | Examples |
| --- | --- |
| **Wallet & keys** | Create / import / revoke wallet, set or change wallet password, reveal mnemonic, export private key, confirm backup, on-chain send |
| **Payouts** | Payout status transitions, EOA auto-send toggle, cron auto-send attempts |
| **Team & access** | Invite / update / remove store users, create / update / delete custom roles, create / revoke API keys |

Each row stores actor email (when known), action id, category, outcome, optional IP, a short summary, and scrubbed metadata (secrets such as passwords, mnemonics, private keys, and API key material are redacted).

## Who can view it

Listing requires store **Modify stores** permission (typically Owner / managers with that permission). The API is `GET /api/setting/find_operation_audit_logs` with session auth—API keys cannot read the audit trail.

## How to use it

1. Filter by category (wallet, payout, access) or actor email / user id.
2. Open a row for resource ids, IP, and metadata.
3. Correlate with [webhooks](/features/webhooks) and [payouts](/features/payouts) when investigating an incident.

<Note>
Audit writes are best-effort: a failed audit insert never blocks the primary business action. Absence of a row is not proof that an action did not occur—cross-check application logs when needed.
</Note>
