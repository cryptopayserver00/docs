---
title: "Wallet setup"
description: "Connect payment destinations for each chain your store accepts."
---

CryptoPayServer supports generated and imported wallets. You can import a mnemonic or private key, and CryptoPayServer encrypts secrets in your database using `ENCRYPTION_KEY`. Each store has one wallet that can derive addresses for multiple chains.

For **HD (mnemonic) wallets**, private keys are derived at signing time and are not kept as per-address ciphertext. Imported private-key wallets still store the encrypted key on the address row. See [Multi-chain wallets](/features/wallet).

<Warning>
Self-hosting does not remove key-management risk. Back up wallet secrets offline, restrict database access, protect `ENCRYPTION_KEY`, and test restoration before receiving production funds.
</Warning>

<Steps>
  <Step title="Select a network mode">
    Choose mainnet or testnet in the app.
  </Step>
  <Step title="Add the store wallet">
    Generate a new mnemonic or import an existing mnemonic / private key. You cannot create a second wallet for the same store.
  </Step>
  <Step title="Enable payment settings">
    Enable each chain you want to accept and review confirmation and invoice-expiry settings.
  </Step>
  <Step title="Test payment">
    Create a small invoice and confirm that the schedule worker detects payment through Blockscan.
  </Step>
</Steps>
