---
title: "Generate a wallet"
description: "Create a new store wallet and back it up safely."
---

Each store has **one wallet**. CryptoPayServer generates a mnemonic for that store, then derives addresses across the chains you enable. Signing uses HD derivation from the encrypted mnemonic at use time—address rows do not retain separate private-key ciphertext for HD wallets.

<Steps>
  <Step title="Generate">
    Open the store wallet area and choose **Generate mnemonic phrase**. Set a wallet password when prompted.
  </Step>
  <Step title="Back up immediately">
    Record the mnemonic offline. Do not treat the application database as your only backup.
  </Step>
  <Step title="Enable chains">
    Turn on the payment methods you need, then confirm the derived receiving address for each chain and network.
  </Step>
  <Step title="Run a test">
    Create and pay a small testnet invoice. Confirm settlement before moving to mainnet.
  </Step>
</Steps>

<Note>
CryptoPayServer is not a managed custody service. You are responsible for wallet recovery and outgoing transaction controls. After a wallet exists for a store, you cannot create a second one for the same store.
</Note>
