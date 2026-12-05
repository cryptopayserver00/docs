---
title: "Tron"
description: "Enable Tron TRX and USDT TRC20 payments for a CryptoPayServer store."
---

Use Tron in CryptoPayServer to accept **TRX** and **USDT (TRC20)** (and USDC when enabled) on Tron. The store records a payment destination and the schedule worker uses Blockscan to detect on-chain settlement.

## Supported assets

| Asset | Type | Notes |
| --- | --- | --- |
| TRX | Native | Main coin; also pays bandwidth / energy when burned |
| USDT | TRC20 | Mainnet contract `TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t` |
| USDC | TRC20 | Optional; confirm the store lists it before invoicing |

Nile testnet uses different TRC20 contract addresses. Always match invoice `network` (`1` mainnet / `2` testnet) to the wallet and explorer you use.

<Steps>
  <Step title="Choose the network">
    Open your store and select mainnet for production or testnet for Tron Nile testing.
  </Step>
  <Step title="Add the wallet">
    In the store wallet area, generate a Tron wallet or import a supported test-only mnemonic or private key. Verify the resulting address.
  </Step>
  <Step title="Confirm Blockscan monitoring">
    Invoice creation for Tron requires Blockscan/node sweep monitoring for that chain. If the wallet UI reports scanning disabled, fix `BLOCKSCAN_BASE_URL` / API token and sweep configuration before going live.
  </Step>
  <Step title="Enable payments">
    Open the store's payment settings, enable Tron, and review invoice expiration and other available payment options.
  </Step>
  <Step title="Create a test invoice">
    Create a small invoice, choose Tron and **USDT** (or TRX), pay it on the selected network, and confirm the worker updates its status.
  </Step>
</Steps>

## USDT TRC20 operations

- TRC20 transfers consume **Energy** (and some Bandwidth). Keep TRX available on the store wallet for fees, or stake / delegate energy so transfers do not fail by burning unexpected TRX.
- Settlement detection depends on Blockscan indexing the store destination address for the selected token symbol (`USDT`, `TRX`, …).
- When creating invoices from the API, use `chain_id` for Tron (`6` in CryptoPayServer store settings), `crypto: "USDT"`, and a `crypto_amount` rounded to USDT's 6 decimals.

<Tip>
Address formats and funds are network-specific. Confirm the store's mainnet/testnet mode before sharing the invoice. Never send mainnet USDT to a Nile test address.
</Tip>

<Warning>
Outgoing USDT also needs energy or TRX burn budget. Test a small payout on the same network before operating at volume.
</Warning>
