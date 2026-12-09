---
title: "Pay Button"
description: "Generate shareable payment links or embeddable HTML buttons for fixed-amount crypto checkout."
---

The **Pay Button** plugin creates a lightweight payment link or embeddable button that generates a CryptoPayServer invoice with a single click.

## Setup

<Steps>
  <Step title="Create a Pay Button">
    Go to **Plugins -> Pay Button** in your store dashboard. Set the button label, amount, fiat currency, and optional redirect URL after payment.
  </Step>
  <Step title="Choose embed or direct link">
    Copy either the hosted payment link or the generated HTML snippet to place on your website, landing page, or social bio.
  </Step>
</Steps>

## Example Embed

```html
<a
  href="https://pay.example.com/plugins/paybutton/123?t=YOUR_SIGNED_ACCESS_TOKEN"
  target="_blank"
  rel="noopener noreferrer"
  style="display:inline-block;padding:10px 18px;background:#0F766E;color:#fff;border-radius:8px;text-decoration:none;font-weight:600;"
>
  Pay with Crypto
</a>
```

## How It Works

1. When a buyer clicks the button and picks a chain/asset, the page calls `POST /api/paybutton/create_pay_button_invoice` using the signed `access_token`.
2. CryptoPayServer validates the rate and creates a standard store invoice.
3. Payment confirmation follows the same settlement, receipt, and [webhook](/features/webhooks) flow as dashboard invoices.

## Best Practices

- Keep the button amount and currency fixed for predictable pricing.
- If you need per-customer `order_id` tracking or dynamic cart totals, create invoices from your backend via `POST /api/invoice/create_invoice` (see [API Reference](/api-reference/overview)).
