---
title: "Invoices"
description: "Create expiring payment requests with a fixed amount and settlement status."
---

An invoice records a fiat amount, selected cryptocurrency, calculated rate, destination, expiration time, and payment state. You can create invoices in the dashboard or through the API.

## Typical flow

1. Select the store, chain, amount, and currency.
2. CryptoPayServer validates the current price through the configured Blockscan/node service.
3. Share the public invoice checkout with the customer.
4. The worker scans the selected network.
5. Reports, notifications, and webhooks update as payment state changes.

For Bitcoin, an invoice can include on-chain and Lightning payment options when both are configured.

When store [escrow](/features/escrow) is enabled, a settled invoice also moves to `escrow_status=held` until you release (split) or refund it.
