---
title: "XRP Ledger"
description: "Enable XRP Ledger payments for a CryptoPayServer store."
---

Use XRP Ledger in CryptoPayServer to accept XRP payments on the XRP Ledger. The store records a payment destination and the schedule worker uses Blockscan to detect on-chain settlement.

<Steps>
  <Step title="Choose the network">
    Open your store and select mainnet for real XRP or testnet for testing with the supported XRP test network.
  </Step>
  <Step title="Add the wallet">
    In the store wallet area, generate a XRP Ledger wallet or import a supported test-only mnemonic or private key. Verify the resulting address.
  </Step>
  <Step title="Enable payments">
    Open the store's payment settings, enable XRP Ledger, and review invoice expiration and other available payment options.
  </Step>
  <Step title="Create a test invoice">
    Create a small invoice, choose XRP Ledger, pay it on the selected network, and confirm the worker updates its status.
  </Step>
</Steps>

<Tip>
Address formats and funds are network-specific. Confirm the store's mainnet/testnet mode before sharing the invoice.
</Tip>
