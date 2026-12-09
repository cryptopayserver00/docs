---
title: "CryptoPayServer Documentation"
sidebarTitle: "Overview"
description: "Run your own multi-chain payment gateway for stores, invoices, payouts, and payment automation."
mode: "wide"
---

CryptoPayServer is an open-source, self-hosted merchant payment gateway. Create stores, connect non-custodial wallets, issue multi-chain invoices, track settlement, and automate fulfillment with API keys and signed webhooks.

<CardGroup cols={2}>
  <Card
    title="Quickstart"
    icon="rocket"
    href="/getting-started/register-account"
    arrow="true"
  >
    Register an account, create a store, connect a wallet, and issue your first invoice.
  </Card>
  <Card
    title="API Reference"
    icon="terminal"
    href="/api-reference/overview"
    arrow="true"
  >
    Integrate checkout invoices, payouts, and signed webhooks with `X-API-Key`.
  </Card>
  <Card
    title="Store Plugins"
    icon="puzzle-piece"
    href="/plugins/index"
    arrow="true"
  >
    Enable Shopify, Point of Sale, Pay Button, and Crowdfunding for your store.
  </Card>
  <Card
    title="Self-Hosting"
    icon="server"
    href="/deployment/self-hosting"
    arrow="true"
  >
    Deploy the app, schedule worker, and MySQL 8 on your own infrastructure with Docker Compose.
  </Card>
</CardGroup>

## Core capabilities

<CardGroup cols={3}>
  <Card title="Invoices & Checkout" icon="file-invoice-dollar" href="/features/invoices">
    Hosted checkout pages, expiration rules, and automatic on-chain payment matching.
  </Card>
  <Card title="Pull Payments & Payouts" icon="money-bill-transfer" href="/features/payouts">
    Approve refunds, scheduled disbursements, and batch payouts directly from store wallets.
  </Card>
  <Card title="Escrow & Webhooks" icon="shield-check" href="/features/escrow">
    Built-in escrow flows, CREATE2 deposit addresses, and HMAC-signed webhook delivery.
  </Card>
</CardGroup>

## Supported payment networks

CryptoPayServer supports **Bitcoin** (on-chain and **Lightning Network**), **Litecoin**, **Bitcoin Cash**, **XRP**, **TON**, **Tron**, **Solana**, **Ethereum**, **BSC**, **Arbitrum**, **Arbitrum Nova**, **Avalanche**, **Polygon**, **Base**, and **Optimism** — with independent mainnet and testnet support per store.

<Note>
  CryptoPayServer is a merchant payment gateway. It is not a portfolio tracker, exchange, custodian, or buy-and-hold wallet application.
</Note>
