---
title: "Crowdfunding"
description: "Launch a public crypto fundraising page with live progress tracking."
---

The **Crowdfunding** plugin provides a public campaign page where supporters contribute directly to your store's non-custodial wallets while progress updates automatically as invoices settle.

## Setup

<Steps>
  <Step title="Create a campaign">
    Navigate to **Plugins -> Crowdfunding** and set the campaign title, description, target amount, currency, and optional start/end dates.
  </Step>
  <Step title="Configure perks (optional)">
    Add suggested contribution tiers or perks so supporters can pick a preset amount or enter a custom contribution.
  </Step>
  <Step title="Publish and share">
    Share the public campaign URL (secured by its signed `access_token`). Supporters can view live progress without signing in.
  </Step>
</Steps>

## Public Endpoints

- `GET /api/crowdfund/find_crowdfund_public` — Fetches public campaign details, goal, and settled contribution totals.
- `POST /api/crowdfund/create_crowdfund_invoice` — Creates a contribution invoice linked to the campaign.

## Settlement & Tracking

- Every contribution is a standard CryptoPayServer invoice tagged with the crowdfund source (`source_type = crowdfund`).
- Only settled invoices count toward the campaign progress bar.
- Funds go directly to your store's configured wallets (or CREATE2 deposit addresses if enabled); CryptoPayServer does not hold or pool funds on your behalf.
