---
title: "Introduction"
description: "Learn what CryptoPayServer does and where it fits in a merchant payment flow."
---

CryptoPayServer is an open-source payment gateway that you run on your own server. It gives merchants a web dashboard and checkout flow for accepting cryptocurrency across multiple chains.

## What you can do

- Create stores with independent wallets and payment settings.
- Generate invoices and public checkout links.
- Share reusable Payment Requests.
- Offer Pull Payments and process payouts (EOA, Tron multisig, optional EOA auto-send).
- Review transaction and payment reports.
- Send signed webhooks and inspect delivery history from Settings.
- Connect Shopify, Point of Sale, Pay Button, or Crowdfunding plugins.
- Give team members built-in or custom roles and review the store audit log.
- Protect accounts with TOTP 2FA and login codes.

Wallet mnemonics and private keys can be generated or imported. Secrets are encrypted with your `ENCRYPTION_KEY` before being stored in MySQL. HD wallets derive signing keys at use time. You remain responsible for backups, access control, and secure key management.

## How settlement works

The Next.js application stores merchant data through Prisma. A separate schedule worker runs recurring jobs. For on-chain scanning and prices, CryptoPayServer calls the external Blockscan/node service configured by `BLOCKSCAN_BASE_URL`. Lightning invoices use your configured Lightning backend.

<Warning>
Configure and monitor Blockscan before accepting production payments. Without it, on-chain settlement, transaction history, and the testnet faucet cannot operate correctly.
</Warning>
