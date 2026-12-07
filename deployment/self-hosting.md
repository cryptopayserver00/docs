---
title: "Self-hosting"
description: "Deploy CryptoPayServer with Docker Compose, MySQL 8, a worker, and Blockscan."
---

The standard deployment runs the Next.js app, schedule worker, and MySQL 8 with Docker Compose. The app listens on container port `3000` and is exposed on host port `8888`.

## Required configuration

Create strong, distinct values for:

- `SESSION_SECRET`: session and token signing; use at least 32 random characters.
- `ENCRYPTION_KEY`: encrypts wallet and service secrets; use at least 32 random characters.
- `CRON_SECRET`: authenticates worker requests; use at least 16 random characters.
- `DATABASE_URL`: MySQL 8 connection string used by Prisma.
- `APP_BASE_URL`: public absolute URL, such as `https://pay.example.com`.
- `BLOCKSCAN_BASE_URL`: external Blockscan/node API base URL.
- `BLOCKSCAN_API_TOKEN`: token accepted by that Blockscan/node service.

Prefer the repository `docker-compose.yml`. The published image tag is currently `viper00/cryptopayserver:0.0.3`. The MySQL service name in Compose is `db`.

```yaml
services:
  app:
    image: viper00/cryptopayserver:0.0.3
    ports:
      - "8888:3000"
    env_file: .env.production
    depends_on:
      db:
        condition: service_healthy

  worker:
    image: viper00/cryptopayserver:0.0.3
    command: node scripts/schedule-worker.mjs
    env_file: .env.production
    environment:
      ENABLE_SCHEDULE_WORKER: "true"
      SCHEDULE_BASE_URL: http://app:3000/api/schedule/
    depends_on:
      app:
        condition: service_healthy

  db:
    image: mysql:8.0
    environment:
      MYSQL_DATABASE: cryptopayserver
      MYSQL_USER: cryptopay
      MYSQL_PASSWORD: change-me
      MYSQL_ROOT_PASSWORD: change-root
```

Inside Compose, `DATABASE_URL` should point at host `db`, not `localhost`. Run Prisma migrations before serving production traffic. Put a TLS reverse proxy in front of port `8888`; do not expose MySQL publicly.

## Verify the deployment

```bash
curl https://pay.example.com/api/health
```

`database` should be `up`. Blockscan appears as `up` when configured; the health endpoint reports it as `skipped` when unset. Also inspect worker logs and complete a low-value test payment.

## Optional configuration

- `ALCHEMY_API_KEY`: richer NFT indexing on **My Assets** (falls back to curated collections when unset).
- Shopify Admin credentials are stored encrypted in the database after you save them in **Plugins → Shopify**—they are not env vars.
- After upgrading HD-wallet storage, optionally clear leftover per-address private-key ciphertext with `scripts/clear-hd-private-keys.mjs` (dry-run first, then `--apply`). See [Multi-chain wallets](/features/wallet).

## Production checklist

- Persist and back up MySQL.
- Back up wallet recovery material separately.
- Protect and rotate secrets with a documented recovery plan.
- Configure SMTP if you need password-reset email.
- Monitor app, worker, MySQL, Blockscan, and webhook delivery history.
- Restrict account and payout permissions with RBAC; review the store [audit log](/features/audit-log) after sensitive ops.
- For escrow / CREATE2 / Tron multisig, complete the [Escrow ops runbook](/deployment/escrow-ops-runbook) Nile drill and mainnet small-amount checklist.
