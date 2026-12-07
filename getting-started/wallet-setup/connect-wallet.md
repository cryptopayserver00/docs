---
title: "Import a wallet"
description: "Connect an existing mnemonic or private key to a store."
---

Import is available only when the store does not already have a wallet. CryptoPayServer derives multi-chain addresses from an imported mnemonic, or binds a single-chain address from an imported private key.

Mnemonic imports follow the same HD-only signing model as generated wallets. Private-key imports keep the encrypted key on the address row for that chain.

<Steps>
  <Step title="Open import">
    In the store wallet area, choose **Import**, then pick mnemonic phrase or private key.
  </Step>
  <Step title="Enter the secret">
    Type the mnemonic or private key over a trusted connection. Phrase word order and spacing matter.
  </Step>
  <Step title="Set a wallet password">
    Protect local wallet actions with a wallet password, then confirm the derived addresses.
  </Step>
  <Step title="Enable payment methods">
    Turn on the chains you accept and create a low-value test invoice.
  </Step>
</Steps>

The secret is encrypted at rest in MySQL with `ENCRYPTION_KEY`. Anyone with both the database and that key may be able to recover it, so secure and back up them separately.
