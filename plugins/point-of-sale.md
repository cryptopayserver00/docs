---
title: "Point of Sale"
description: "Create a shareable or tablet-friendly Point of Sale storefront backed by CryptoPayServer invoices."
---

The **Point of Sale (POS)** plugin lets merchants run a public checkout page for in-person counters, pop-ups, or simple digital catalogs without building a custom backend.

## Prerequisites

- A store with at least one enabled wallet and payment setting (mainnet or testnet).
- A working price source so fiat prices convert cleanly to crypto amounts.

## Setup

<Steps>
  <Step title="Open Plugins -> Point of Sale">
    Create a new POS app under your store and choose a title, display currency, and view style (keypad, item grid, or cart).
  </Step>
  <Step title="Configure items and tipping">
    Add catalog items with prices and optional descriptions, or enable custom amounts and tips for counter checkout.
  </Step>
  <Step title="Share the public POS URL">
    Copy the generated public link. The URL carries a signed **access token** (`?t=` / `access_token`) scoped to that POS app—no merchant API key is exposed to the browser.
  </Step>
</Steps>

## Checkout Flow

1. The customer selects items or enters an amount on the public POS page.
2. The page calls `POST /api/pointofsale/create_point_of_sale_invoice` with the POS `access_token`.
3. CryptoPayServer creates a standard store invoice and redirects to the hosted checkout page.
4. Once paid on-chain (or via Lightning), the invoice settles and triggers any configured store [webhooks](/features/webhooks) or email rules.

## Security Notes

- Treat the public POS URL as a payment surface: anyone with the link can create new invoices for your store, but they cannot view store settings or withdraw funds.
- For server-to-server storefronts or custom order IDs, use the [Custom API Integration](/integrations/custom-integration) instead.
