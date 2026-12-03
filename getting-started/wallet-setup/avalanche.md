---
title: "Avalanche"
description: "Enable Avalanche payments for a CryptoPayServer store."
---

Use Avalanche in CryptoPayServer to accept AVAX payments on Avalanche C-Chain. The store records a payment destination and the schedule worker uses Blockscan to detect on-chain settlement.

<Steps>
  <Step title="Choose the network">
    Open your store and select mainnet for real AVAX or testnet for testing with Avalanche Fuji testnet.
  </Step>
  <Step title="Add the wallet">
    In the store wallet area, generate a Avalanche wallet or import a supported test-only mnemonic or private key. Verify the resulting address.
  </Step>
  <Step title="Enable payments">
    Open the store's payment settings, enable Avalanche, and review invoice expiration and other available payment options.
  </Step>
  <Step title="Create a test invoice">
    Create a small invoice, choose Avalanche, pay it on the selected network, and confirm the worker updates its status.
  </Step>
</Steps>

<Tip>
Address formats and funds are network-specific. Confirm the store's mainnet/testnet mode before sharing the invoice.
</Tip>
