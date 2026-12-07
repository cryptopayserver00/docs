---
title: "Multi-chain wallets"
description: "Manage store payment destinations, HD signing, and My Assets portfolio views."
---

Each store can generate or import supported wallet credentials and enable payment methods independently. CryptoPayServer supports BTC, LTC, BCH, XRP, TON, Tron, Solana, Ethereum, BSC, Arbitrum, Arbitrum Nova, Avalanche, Polygon, Base, Optimism, and Bitcoin Lightning.

## Security model

Mnemonics, imported private keys, and supported Lightning backend credentials are encrypted in your database with `ENCRYPTION_KEY`. Rotate access carefully: losing the key can make encrypted data unavailable, while exposing it with a database copy can expose wallet secrets.

### HD-only signing

For mnemonic (HD) wallets, CryptoPayServer **derives private keys at use time** from the encrypted mnemonic. Per-address `private_key` rows for HD wallets are left empty on create/import and are not required for sends, payouts, or Lightning-related signing paths that go through `resolveSigningKey`.

- **HD wallets** — mnemonic encrypted at rest; signing material derived when needed
- **Imported private-key wallets** — the imported key remains encrypted on the address row (no mnemonic)

After upgrading, you can clear leftover HD address ciphertext with a dry-run then apply:

```bash
node --env-file=.env scripts/clear-hd-private-keys.mjs
node --env-file=.env scripts/clear-hd-private-keys.mjs --apply
```

Sensitive actions (reveal mnemonic, export key, change wallet password, revoke, send) are written to the store [audit log](/features/audit-log).

## Network modes

Use the store's mainnet/testnet setting consistently. Addresses and funds are network-specific. Always run a low-value invoice after changing wallet or payment settings.

## My Assets

Under **Wallets → My Assets**, the store wallet shows balances and recent activity. On EVM networks, additional tabs are available:

| Tab | Purpose |
| --- | --- |
| **NFTs** | Collectibles for the selected address (Alchemy when `ALCHEMY_API_KEY` is set; otherwise a curated fallback) |
| **DeFi** | Read-only positions / portfolio hints for the address |
| **Spending Caps** | ERC-20 allowances; revoke approvals with a confirmed send |

These views help operators inspect the payment wallet. CryptoPayServer remains a merchant gateway—not a full portfolio or trading product.
