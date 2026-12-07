---
title: "Dashboard and access"
description: "Operate stores, notifications, security, and team access from one dashboard."
---

The dashboard gives you store-scoped access to invoices, payment requests, pull payments, payouts, reports, wallets, and settings. In-app notifications surface merchant activity without requiring an external service.

## Roles

CryptoPayServer includes Owner, Manager, Employee, and Guest roles. You can also create custom roles for narrower access. Give wallet, payout, API-key, and user-management permissions only to trusted operators.

Sensitive team, wallet, and payout actions are recorded in the store [audit log](/features/audit-log) under **Settings → Team & access → Audit log**.

## Account security

- TOTP two-factor authentication
- Login-code checks
- SMTP-backed password reset
- Session protection with `SESSION_SECRET`
- Store-scoped [operation audit log](/features/audit-log) for key, payout, and role changes

Optional Telegram operations alerts cover registration and login events only.
