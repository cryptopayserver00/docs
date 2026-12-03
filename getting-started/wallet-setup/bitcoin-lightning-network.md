---
title: "Bitcoin Lightning"
description: "Connect a supported Lightning backend for fast Bitcoin invoices."
---

Lightning support is configured per store and is separate from the on-chain Bitcoin wallet. CryptoPayServer supports LND, Core Lightning, LNBits, LNDHub, Blink, and OpenNode backends.

<Steps>
  <Step title="Choose a backend">
    Open the store's Lightning wallet settings and select your backend type.
  </Step>
  <Step title="Enter connection credentials">
    Provide the server URL and the credentials required by that backend. CryptoPayServer encrypts stored Lightning credentials.
  </Step>
  <Step title="Test the connection">
    Use the connection test and resolve certificate, macaroon, rune, token, or URL errors before enabling Lightning.
  </Step>
  <Step title="Create a test invoice">
    Create a small BTC invoice with Lightning enabled and pay its BOLT11 invoice. Confirm the worker marks it paid.
  </Step>
</Steps>

<Note>
Eclair is not supported.
</Note>
