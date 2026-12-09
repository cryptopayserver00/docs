---
title: "API Reference"
description: "Complete OpenAPI 3.0.3 reference for CryptoPayServer's merchant, checkout, escrow, payout, webhook, plugin, and reporting endpoints."
---

CryptoPayServer's OpenAPI specification covers all merchant-facing and checkout-facing endpoints. Account authentication/2FA, RBAC role management, wallet private-key operations, and internal cron routes are intentionally excluded.

## Authentication Modes

Each endpoint in the OpenAPI spec declares which authentication scheme(s) it accepts:

| Scheme | Header / Parameter | Typical Use |
| --- | --- | --- |
| **Store API Key** (`ApiKeyAuth`) | `X-API-Key: cps_...` | Server-to-server invoice creation, order polling, escrow release/refund, CREATE2 sweep queueing |
| **Public Access Token** (`AccessTokenQuery`) | `?access_token=...` | Checkout pages, Payment Requests, Pull Payments, Pay Buttons, POS, and Crowdfunds |
| **Session Cookie** (`SessionCookie`) | Authenticated browser session | Store operations (payout approvals, multisig proposals, webhook management, reports, audit logs) |

### Store API Key Permissions

| Permission ID | Scope | Supported Endpoints |
| --- | --- | --- |
| `1` | View invoices | `find_invoice_by_order_id`, `find_escrow_reconciliation` |
| `2` | Create an invoice | `create_invoice`, `find_invoice_by_order_id`, `find_escrow_reconciliation` |
| `3` | Modify invoices | `release_invoice_escrow`, `refund_invoice_escrow`, `create_deposit_sweep_job` |

## Included API Groups

1. **Invoices** — Create invoices, look up by `order_id` or `id`, list by source, create from Payment Requests.
2. **Escrow** — Release held escrow funds, initiate refunds, and query escrow reconciliation reports.
3. **CREATE2 Sweeps** — Queue sweep jobs, execute hot-wallet sweeps, and propose/sign/broadcast multisig sweeps.
4. **Payment Requests** — Create, list, view, and update reusable payment request links.
5. **Pull Payments & Payouts** — Create pull payments, submit payout claims, approve/update payouts, and run multisig payout flows.
6. **Plugins (POS / Pay Button / Crowdfund)** — Create checkout invoices from embedded buttons, POS terminals, and crowdfund campaigns.
7. **Webhooks** — Manage store webhooks, trigger test deliveries, list delivery logs, and retry failed deliveries.
8. **Reporting & Audit** — Query store financial reports and operation audit logs.
9. **Utilities** — Exchange rates, network sync status, and service health check.

## Response Envelope

```json
{
  "result": true,
  "message": "",
  "data": {}
}
```

- Business validation errors may return HTTP `200` with `"result": false` and a human-readable `message`.
- Authentication / permission failures return HTTP `401` or `403`.
- Rate-limited requests return HTTP `429`.

## OpenAPI Specification

The machine-readable OpenAPI 3.0.3 file lives at `/openapi.yaml` and can be imported directly into Mintlify, Scalar, Postman, or Insomnia.
