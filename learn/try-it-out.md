---
title: "Try it out"
description: "Safely test the CryptoPayServer checkout flow on testnet."
---

The safest evaluation path is a self-hosted testnet store.

<Steps>
  <Step title="Deploy CryptoPayServer">
    Follow the [self-hosting guide](/deployment/self-hosting). Confirm `GET /api/health` can reach MySQL and that Blockscan is configured.
  </Step>
  <Step title="Create an account and store">
    Register, sign in, and create a store. Select testnet before connecting a wallet.
  </Step>
  <Step title="Connect a testnet wallet">
    Generate a wallet or import a test-only mnemonic or private key. Never reuse production secrets in a test deployment.
  </Step>
  <Step title="Create a small invoice">
    Choose an enabled testnet payment method, create an invoice, and open its checkout link.
  </Step>
  <Step title="Fund and pay">
    For supported test networks, use `/freecoin` to request test coins. Pay the invoice and watch the worker update its status.
  </Step>
</Steps>

<Tip>
Test webhooks with a reachable HTTPS endpoint and verify `X-CryptoPay-Signature` before processing the event.
</Tip>
