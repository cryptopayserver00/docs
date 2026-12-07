> **Project-specific instructions:** Keep this file aligned with the real CryptoPayServer product.

# Documentation project instructions

## About this project

- This is a Mintlify documentation site.
- Pages use Markdown or MDX with YAML frontmatter.
- Navigation and site configuration live in `docs.json`.
- CryptoPayServer is an open-source, self-hosted merchant multi-chain payment gateway.

## Terminology

- Use **store** for the merchant configuration boundary.
- Use **invoice** for a fixed payment request created by the dashboard or API.
- Use **Payment Request**, **Pull Payment**, and **Payout** only for their distinct product workflows.
- Use **Blockscan/node** for the external service configured by `BLOCKSCAN_BASE_URL`.
- Use **API key** for a store credential sent in `X-API-Key`. Live key routes today: create invoice, find by `order_id`, release/refund escrow (`refund_id` required; partial refunds supported while held), create deposit sweep job, and escrow reconciliation. Do not document unused Greenfield-style permission ids as live.
- Use **checkout access token** for public Payment Request / Pull Payment / plugin / invoice links (`?t=`). Do not confuse with API keys or Shopify Admin tokens.
- Use **escrow** for the application-level hold (`held` → `released` / `refunded`) after settlement.
- Use **CREATE2 deposits** for per-invoice deterministic addresses (`deposit_mode=create2`) via `DepositFactory`; fixed mode remains the default.
- Payout execution supports **EOA** (all chains), **EOA auto-send** cron when enabled, and **Tron Account Permission multisig** (`payout_mode=multisig`); do not claim Safe/EVM multisig.
- HD wallets derive signing keys at use time; do not document per-address private-key storage for mnemonic wallets.
- Escrow ops: beneficiary allowlist, emergency payout pause, and `find_escrow_reconciliation` are live; follow [Escrow ops runbook](/deployment/escrow-ops-runbook) for Nile/mainnet drills.
- Store **audit log** covers wallet key, payout, and team/role/API-key changes under Settings.
- Do not describe CryptoPayServer as a portfolio, exchange, custodian, or buy-and-hold app. My Assets NFT/DeFi/caps views are operator tooling on the payment wallet only.

## Style preferences

- Use active voice and second person.
- Keep sentences concise.
- Use sentence case for headings.
- Bold UI labels and use code formatting for files, commands, paths, headers, and environment variables.
- Every page must have `title` and `description` frontmatter.
- Prefer Steps, Cards, Accordions, Notes, and Warnings when they improve scanning.

## Content boundaries

- Document only behavior that exists in the product.
- Shopify, Point of Sale, Pay Button, and Crowdfunding are available first-party plugins; WooCommerce is not.
- Do not claim Tor containers, Eclair, Payjoin, Greenfield/BitPay API compatibility, CryptoId pairing, a foundation, or an official WooCommerce plugin.
- Do not document `COINGECKO_AUTH` as required; optional rate providers belong in deployment docs only when wired.
