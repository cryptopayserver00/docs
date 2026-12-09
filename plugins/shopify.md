---
title: "Shopify"
description: "Create CryptoPayServer checkout invoices from Shopify orders via Admin API and signed webhooks."
---

The Shopify plugin maps paid or created Shopify orders to CryptoPayServer invoices. Configure it under **Plugins → Shopify**.

## What you need

- A self-hosted CryptoPayServer store with a wallet and payment settings for the chain/crypto you want to charge
- A Shopify custom app with Admin API access
- The shop name, Admin API access token, and API secret key (used for webhook HMAC)

## Setup

<Steps>
  <Step title="Create a custom app in Shopify">
    In Shopify Admin, create a custom app with permission to read orders. Install it and copy the **Admin API access token** and **API secret key**.
  </Step>
  <Step title="Save credentials in CryptoPayServer">
    Open **Plugins → Shopify**, enter the shop name (for example `your-store.myshopify.com` or `your-store`), paste the Admin API access token and API secret, pick default `chain_id` / crypto, and save.
  </Step>
  <Step title="Test the connection">
    Use **Test connection** to confirm Admin API access before registering webhooks.
  </Step>
  <Step title="Register the orders webhook">
    Use **Register webhooks** so Shopify posts order events to `POST /api/shopify/webhook` on your CryptoPayServer host. The UI shows the exact callback URL.
  </Step>
</Steps>

CryptoPayServer verifies `X-Shopify-Hmac-Sha256` against the stored API secret (raw body). Keep TLS termination correct so the body bytes Shopify signed are what your app receives.

## Order → invoice flow

1. Shopify sends an order webhook (or you trigger checkout from a linked order).
2. CryptoPayServer creates a store invoice for the order amount/currency using the plugin defaults.
3. The plugin stores an order link (Shopify order id ↔ invoice `order_id` + checkout URL).
4. Share or redirect the buyer to the CryptoPayServer checkout link.
5. Prefer your own [signed CryptoPayServer webhooks](/features/webhooks) to mark the merchant order paid after `invoice.settled`.

## Operational notes

- Secrets are encrypted at rest with `ENCRYPTION_KEY`; the UI only shows whether a secret is already saved.
- Re-register webhooks after changing `APP_BASE_URL` or moving hosts.
- Disable the plugin to stop creating new invoices from Shopify events.
- This is not the Shopify Payments processor—CryptoPayServer remains the settlement rail.

<Warning>
Do not paste Admin API tokens into browser-side code or public repos. Rotate the custom app credentials if they leak.
</Warning>

For a backend-only storefront without Shopify, use the [custom API integration](/integrations/custom-integration).
