---
title: "Architecture"
description: "Understand CryptoPayServer's application, data, worker, and chain-service boundaries."
---

## Components

### Next.js application

The application serves the merchant UI, public checkout pages, store pages at `/s/{slug}`, and API routes under `/api`. It handles sessions, RBAC, API keys, webhooks, and business workflows.

### Prisma and MySQL 8

Prisma reads and writes stores, users, roles, encrypted wallet data, invoices, payout records, notifications, settings, and webhook deliveries in MySQL.

### Schedule worker

`scripts/schedule-worker.mjs` calls protected schedule routes using `CRON_SECRET`. It drives recurring settlement checks and retry work. Running only the web application is not sufficient for reliable payment processing.

### Blockscan/node

The external service at `BLOCKSCAN_BASE_URL` provides on-chain scanning and prices used for settlement. CryptoPayServer sends `BLOCKSCAN_API_TOKEN` as its service credential. This is a separate dependency, not an embedded chain node.

### Lightning backends

Bitcoin Lightning invoices connect to a merchant-selected LND, Core Lightning, LNBits, LNDHub, Blink, or OpenNode backend.

## Payment flow

1. A merchant or API client creates an invoice.
2. CryptoPayServer validates store access and payment settings.
3. The application stores the invoice and returns its public access information.
4. The customer pays an on-chain address or Lightning invoice.
5. The worker checks Blockscan or the Lightning backend.
6. CryptoPayServer updates state, reports, in-app notifications, and signed webhooks.

## Trust boundaries

Keep the browser away from API keys and wallet secrets. Treat MySQL and `ENCRYPTION_KEY` as separate sensitive assets. Authenticate worker traffic with `CRON_SECRET`, protect Blockscan with its API token, and terminate TLS before the application.
