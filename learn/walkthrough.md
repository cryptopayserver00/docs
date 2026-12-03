---
title: "Product walkthrough"
description: "Follow a payment from store setup to confirmed settlement."
---

<Steps>
  <Step title="Secure your account">
    Register, verify login codes when requested, and enable TOTP 2FA. Add team members with Owner, Manager, Employee, Guest, or a custom role.
  </Step>
  <Step title="Create a store">
    Set the store name, default currency, checkout preferences, email settings, and notification behavior.
  </Step>
  <Step title="Add payment methods">
    Generate or import wallets, then enable the required chain and mainnet or testnet in payment settings. Configure a Lightning backend separately if needed.
  </Step>
  <Step title="Create an invoice">
    Enter the amount, currency, chain, and optional buyer or notification details. CryptoPayServer records the price and payment destination.
  </Step>
  <Step title="Receive settlement updates">
    The schedule worker checks on-chain payments through Blockscan and Lightning payments through your backend. The dashboard, reports, notifications, and webhooks reflect the resulting state.
  </Step>
</Steps>
