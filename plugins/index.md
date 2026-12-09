---
title: "Plugins"
description: "First-party commerce plugins: Shopify, Point of Sale, Pay Button, and Crowdfunding."
---

CryptoPayServer ships first-party plugins under **Plugins**. They create store invoices through the same non-custodial payment rails as the dashboard.

<CardGroup cols={2}>
  <Card title="Shopify" icon="bag-shopping" href="/plugins/shopify">
    Map Shopify orders to CryptoPayServer invoices with Admin API credentials and HMAC webhooks.
  </Card>
  <Card title="Point of Sale" icon="cash-register" href="/plugins/point-of-sale">
    Run a shareable or tablet-friendly POS storefront backed by store invoices.
  </Card>
  <Card title="Pay Button" icon="hand-pointer" href="/plugins/pay-button">
    Embed a fixed-amount crypto payment button or shareable checkout link anywhere.
  </Card>
  <Card title="Crowdfunding" icon="bullseye" href="/plugins/crowdfunding">
    Launch a public fundraising campaign page with live settled progress tracking.
  </Card>
</CardGroup>

## Plugin Status

| Plugin | Status | How it works |
| --- | --- | --- |
| **Shopify** | Available | Admin API + inbound HMAC webhook → invoice + checkout link. See [Shopify](/plugins/shopify). |
| **Point of Sale** | Available | Merchant configures a public POS page; buyers pay with a public access token. |
| **Pay Button** | Available | Embeddable / shareable pay link that creates an invoice for a fixed amount. |
| **Crowdfunding** | Available | Public campaign page that creates invoices toward a fundraising goal. |
| **WooCommerce** | Not available | No official CryptoPayServer plugin. |

## Public Access Tokens

POS, Pay Button, and Crowdfunding public pages use a store-scoped **checkout access token** (`?t=` / `access_token`), not a merchant API key. Treat those links like payment pages: anyone with the URL can create invoices under the configured limits.

Public routes (token-checked in handlers):

- `GET /api/crowdfund/find_crowdfund_public`
- `POST /api/crowdfund/create_crowdfund_invoice`
- `POST /api/paybutton/create_pay_button_invoice`
- `POST /api/pointofsale/create_point_of_sale_invoice`

For a custom storefront or server-to-server checkout, prefer the [Custom API integration](/integrations/custom-integration) and [signed webhooks](/features/webhooks).
