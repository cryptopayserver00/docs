---
title: "Multi-chain wallets"
description: "Manage store payment destinations across supported networks."
---

Each store can generate or import supported wallet credentials and enable payment methods independently. CryptoPayServer supports BTC, LTC, BCH, XRP, TON, Tron, Solana, Ethereum, BSC, Arbitrum, Arbitrum Nova, Avalanche, Polygon, Base, Optimism, and Bitcoin Lightning.

## Security model

Mnemonics, private keys, and supported backend credentials are encrypted in your database with `ENCRYPTION_KEY`. Rotate access carefully: losing the key can make encrypted data unavailable, while exposing it with a database copy can expose wallet secrets.

## Network modes

Use the store's mainnet/testnet setting consistently. Addresses and funds are network-specific. Always run a low-value invoice after changing wallet or payment settings.
