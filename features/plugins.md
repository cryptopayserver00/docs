---
title: "Plugin status"
description: "First-party commerce plugins: Shopify, Point of Sale, Pay Button, and Crowdfunding."
---

CryptoPayServer ships first-party plugins under **Plugins**. They create store invoices through the same payment rails as the dashboard—they are not separate custodial products.

| Plugin | Status | How it works |
| --- | --- | --- |
| **Shopify** | Available | Admin API + inbound HMAC webhook → invoice + checkout link. See [Shopify](/integrations/shopify). |
| **Point of Sale** | Available | Merchant configures a public POS page; buyers pay with a public access token. |
| **Pay Button** | Available | Embeddable / shareable pay link that creates an invoice for a fixed amount. |
| **Crowdfunding** | Available | Public campaign page that creates invoices toward a fundraising goal. |
| **WooCommerce** | Not available | No official CryptoPayServer plugin. |

## Public access tokens

POS, Pay Button, and Crowdfunding public pages use a store-scoped **checkout access token** (`?t=` / `access_token`), not a merchant API key. Treat those links like payment pages: anyone with the URL can create invoices under the configured limits.

Public routes (token-checked in handlers):

- `GET /api/crowdfund/find_crowdfund_public`
- `POST /api/crowdfund/create_crowdfund_invoice`
- `POST /api/paybutton/create_pay_button_invoice`
- `POST /api/pointofsale/create_point_of_sale_invoice`

## Integration tip

For a custom storefront or server-to-server checkout, prefer the [custom API integration](/integrations/custom-integration) and [signed webhooks](/features/webhooks) instead of scraping plugin pages.
