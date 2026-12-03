---
title: "CryptoPayServer"
description: "Run your own multi-chain payment gateway for stores, invoices, payouts, and payment automation."
---

# Accept cryptocurrency on infrastructure you control

CryptoPayServer is an open-source, self-hosted merchant payment gateway. You create stores, connect wallets, issue invoices, track settlement, and automate your backend with API keys and signed webhooks.

<CardGroup cols={2}>
  <Card title="Start accepting payments" icon="rocket" href="/getting-started/register-account">
    Register, create a store, connect a wallet, and issue your first invoice.
  </Card>
  <Card title="Self-host CryptoPayServer" icon="server" href="/deployment/self-hosting">
    Deploy the app, schedule worker, and MySQL 8 with Docker Compose.
  </Card>
  <Card title="Build an integration" icon="code" href="/integrations/custom-integration">
    Create invoices with `X-API-Key` and react to signed webhooks.
  </Card>
  <Card title="Explore the architecture" icon="diagram-project" href="/deployment/architecture">
    Understand the Next.js, Prisma, MySQL, worker, and Blockscan components.
  </Card>
</CardGroup>

## Supported payment networks

CryptoPayServer supports BTC and Bitcoin Lightning, LTC, BCH, XRP, TON, Tron, Solana, Ethereum, BSC, Arbitrum, Arbitrum Nova, Avalanche, Polygon, Base, and Optimism. Each store can use mainnet or testnet.

<Note>
CryptoPayServer is a merchant gateway. It is not a portfolio tracker, exchange, custodian, or buy-and-hold application.
</Note>

## Useful links

- [Product site](https://cryptopayserver.online)
- [Documentation](https://docs.cryptopayserver.online)
- [GitHub](https://github.com/cryptopayserver00/cryptopayserver)
- [Telegram community](https://t.me/cryptopayserver)
