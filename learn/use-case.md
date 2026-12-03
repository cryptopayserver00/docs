---
title: "Use cases"
description: "See the merchant workflows CryptoPayServer supports."
---

## Online checkout

Your backend creates an invoice through `POST /api/invoice/create_invoice`, then redirects the customer to the returned public invoice. A signed webhook tells your backend when the payment changes state.

## Shareable payment collection

Create a Payment Request when you need a reusable public payment page instead of a one-off invoice created by your application.

## Refunds and merchant-funded claims

Use Pull Payments to define funds a recipient can claim. Review the claim and process the related payout from the dashboard.

## Treasury and supplier payouts

Use Payouts to prepare and track outgoing merchant payments. Keep approval and wallet access restricted with RBAC.

## Multi-store operations

Run separate stores for brands, environments, or business units. Each store can have its own wallets, checkout behavior, email settings, notifications, webhooks, and team access.
