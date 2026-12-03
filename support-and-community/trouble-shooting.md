---
title: "Troubleshooting"
description: "Diagnose Docker, MySQL, worker, and Blockscan failures."
---

## The app does not become healthy

Run `GET /api/health` and inspect app logs. A `503` usually means MySQL is unavailable. Verify `DATABASE_URL`, DNS inside the Compose network, MySQL credentials, and that migrations completed.

## MySQL rejects the connection

Confirm the database, user, and password match both the MySQL container and `DATABASE_URL`. From containers, use the Compose service name `db`, not `localhost`.

## Invoices stay processing

Check that the schedule worker is running with `ENABLE_SCHEDULE_WORKER=true`, that `SCHEDULE_BASE_URL` reaches the app, and that app and worker share the same `CRON_SECRET`. Then inspect worker logs.

## On-chain payments are not detected

Set `BLOCKSCAN_BASE_URL` and `BLOCKSCAN_API_TOKEN`, then restart app and worker. Confirm the URL is reachable from the containers and that its token matches the node configuration. The health endpoint reports Blockscan as `skipped` when no URL is configured.

## Webhooks fail

Use a public HTTPS URL, return `2xx` quickly, and inspect webhook delivery records. Redirects are not followed. Confirm your handler verifies the exact raw request body.

## Browser login or CSRF errors

Make `APP_BASE_URL` and allowed origins match the URL users actually open. `localhost` and `127.0.0.1` are different origins.

For unresolved issues, collect sanitized logs and open a [GitHub issue](https://github.com/cryptopayserver00/cryptopayserver/issues).
