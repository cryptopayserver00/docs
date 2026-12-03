---
title: "Why CryptoPayServer"
description: "Compare CryptoPayServer's self-hosted, multi-chain merchant model with other payment approaches."
---

## Compared with hosted processors

Hosted processors operate the payment infrastructure for you. CryptoPayServer runs on your infrastructure and stores merchant data in your database. This gives you control, but you must operate MySQL, backups, TLS, the worker, and Blockscan connectivity.

## Compared with a wallet app

A wallet app primarily sends, receives, and holds assets. CryptoPayServer adds merchant workflows: stores, expiring invoices, payment requests, pull payments, payouts, reports, team roles, API keys, and webhooks.

## Compared with a single-chain gateway

CryptoPayServer can enable several chains for one store, including Bitcoin Lightning and EVM networks. The tradeoff is operational complexity: each enabled network needs a valid wallet and reliable settlement scanning.

## What CryptoPayServer does not claim

CryptoPayServer does not provide BitPay API compatibility, Payjoin, CryptoId pairing, Tor containers, Eclair, or an official WooCommerce plugin. Point of Sale, Pay Button, and Crowdfunding are currently unavailable beta stubs. The Shopify UI is discontinued.
