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
- Use **API key** for a store credential sent in `X-API-Key`, primarily to create invoices.
- Do not describe CryptoPayServer as a portfolio, exchange, custodian, or buy-and-hold app.

## Style preferences

- Use active voice and second person.
- Keep sentences concise.
- Use sentence case for headings.
- Bold UI labels and use code formatting for files, commands, paths, headers, and environment variables.
- Every page must have `title` and `description` frontmatter.
- Prefer Steps, Cards, Accordions, Notes, and Warnings when they improve scanning.

## Content boundaries

- Document only behavior that exists in the product.
- Mark Shopify as discontinued.
- Mark Point of Sale, Pay Button, and Crowdfunding as unavailable beta stubs.
- Do not claim Tor containers, Eclair, Payjoin, Greenfield/BitPay API compatibility, CryptoId pairing, a foundation, or an official WooCommerce plugin.
- Do not document `COINGECKO_AUTH`; it is unused.
