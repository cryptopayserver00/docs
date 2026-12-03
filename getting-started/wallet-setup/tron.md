---
title: "Tron"
description: "Enable Tron payments for a CryptoPayServer store."
---

Use Tron in CryptoPayServer to accept TRX payments on Tron. The store records a payment destination and the schedule worker uses Blockscan to detect on-chain settlement.

<Steps>
  <Step title="Choose the network">
    Open your store and select mainnet for real TRX or testnet for testing with Tron Nile testnet.
  </Step>
  <Step title="Add the wallet">
    In the store wallet area, generate a Tron wallet or import a supported test-only mnemonic or private key. Verify the resulting address.
  </Step>
  <Step title="Enable payments">
    Open the store's payment settings, enable Tron, and review invoice expiration and other available payment options.
  </Step>
  <Step title="Create a test invoice">
    Create a small invoice, choose Tron, pay it on the selected network, and confirm the worker updates its status.
  </Step>
</Steps>

<Tip>
Address formats and funds are network-specific. Confirm the store's mainnet/testnet mode before sharing the invoice.
</Tip>
