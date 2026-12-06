---
title: "CREATE2 deposits"
description: "Per-invoice deterministic deposit addresses via DepositFactory clones."
---

CryptoPayServer can issue a **unique deposit address per invoice** using CREATE2, while keeping the classic **fixed store address** mode available.

## Modes

| `deposit_mode` | Behavior |
| --- | --- |
| `fixed` | Invoice uses the store wallet address from payment settings (unchanged) |
| `create2` | Invoice destination is `predict(factory, salt=keccak(storeId, orderId))` |

If CREATE2 is selected but factory/implementation/treasury are missing, invoice creation **falls back to fixed** and records the reason on the invoice event log.

## Contracts

Source lives in the app repo under `contracts/deposit/`:

- `DepositReceiver.sol` — clone target; treasury can `sweepToken` / `sweepNative`
- `DepositFactory.sol` — EIP-1167 CREATE2 factory with `predictDeposit` / `deployDeposit`

### In-app deploy (recommended)

1. Connect a Tron wallet and enable Tron payment settings for the current network (Nile or mainnet).
2. Open **Store settings → Escrow**.
3. Click **Preview deploy**, review deployer / treasury / contracts.
4. Confirm with account password + wallet password.
5. CPS deploys `DepositReceiver`, then `DepositFactory(implementation, treasury)`, and writes the three addresses into escrow settings (optionally switches deposit mode to CREATE2).

Bytecode is bundled from `contracts/deposit` (`src/lib/create2/artifacts/deposit.json`). Redeploy after contract changes by recompiling artifacts.

### Manual deploy

1. Deploy `DepositReceiver` implementation (no initialize yet)
2. Deploy `DepositFactory(implementation, treasury)`
3. Paste factory, implementation, and treasury into **Store settings → Escrow**

Off-chain prediction uses the same EIP-1167 init code hash as the factory. Tron display addresses are Base58 `T…` derived from the 20-byte CREATE2 result.

## Monitoring

On CREATE2 invoice creation, CryptoPayServer calls Blockscan `bulkStoreUserWallet` for the predicted address so `schedule_blockscan` can match TRC20/TRX receives the same way as fixed addresses.

Counterfactual deposits are supported: users can pay USDT to the address before `deployDeposit` runs. Deploy + sweep later via the treasury (or a queued job).

## Sweep jobs

```bash
curl -X POST "https://pay.example.com/api/invoice/create_deposit_sweep_job" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: cps_your_store_key" \
  -d '{ "store_id": 1, "order_id": 1042 }'
```

This queues a `deposit_sweep_jobs` row (`deploy_required` or `pending`). Escrow **release** also queues the same job by default for CREATE2 invoices (`queue_sweep`).

### Broadcast (EOA treasury)

When the CREATE2 **treasury** is the store Tron payment wallet, operators can broadcast from the invoice Escrow panel (**Broadcast CREATE2 sweep**) or:

```bash
# Session cookie + account/wallet passwords (not API-key)
curl -X POST "https://pay.example.com/api/invoice/execute_deposit_sweep_job" \
  -H "Content-Type: application/json" \
  -d '{
    "store_id": 1,
    "order_id": 1042,
    "account_password": "…",
    "wallet_password": "…"
  }'
```

This runs `DepositFactory.deployDeposit(salt)` (idempotent if already deployed), sets `deposit_deployed=1`, then `DepositReceiver.sweepToken(token, 0)`.

Enable **Store settings → Escrow → Auto-sweep CREATE2 deposits** so `schedule_deposit_sweep_auto` (worker every 2 minutes) executes queued jobs the same way. Auto-sweep requires `treasury ==` store Tron payment address.

### Multisig treasury (Account Permission)

When treasury is a Tron multisig (not the store hot wallet), use the invoice Escrow panel:

1. **Propose multisig sweep** — builds unsigned `deployDeposit` or `sweepToken` (permission id / threshold from **Settings → Payout → Tron**)
2. Collect signatures (`sign_multisig_deposit_sweep`)
3. **Broadcast** — on deploy success, propose the sweep step next

```bash
curl -X POST "https://pay.example.com/api/invoice/propose_multisig_deposit_sweep" \
  -H "Content-Type: application/json" \
  -d '{ "store_id": 1, "order_id": 1042 }'
```

Sign / broadcast APIs mirror payout multisig (`sign_multisig_deposit_sweep`, `broadcast_multisig_deposit_sweep`). Reconciliation includes `sweepProposals`.

## Escrow

CREATE2 only changes **where funds land**. [Escrow](/features/escrow) hold → release / refund still applies after settlement. Release records the 20/80 split payouts; sweep moves tokens from the deposit clone to treasury before those sends.

## Security and trust model

- Salt is `keccak256(storeId, orderId)`. Invoice `order_id` is globally unique and `deposit_salt` is uniquely indexed — collisions are rejected at create time.
- **Tron CREATE2 prefix is `0x41` (TIP-26), not Ethereum `0xff`.** Factory `predictDeposit` and CPS off-chain prediction must match; a `0xff` factory reverts `deployDeposit` with `address mismatch`.
- Only the factory **treasury** may sweep clones or rotate treasury (`setTreasury`). Prefer a multisig treasury.
- Clones initialize once; there is no upgrade proxy and no on-chain pause. Use store **Emergency pause escrow payouts** for ops freezes.
- Always verify predicted addresses against on-chain `DepositFactory.predictDeposit`, then run one Nile `deployDeposit` smoke test before mainnet volume. See the [ops runbook](/deployment/escrow-ops-runbook).

<Warning>
Energy/bandwidth is required for deploy and TRC20 sweeps on Tron. After upgrading CREATE2 bytecode, use **Force redeploy** — invoices created against an old `0xff` factory cannot be swept by a new `0x41` factory. Third-party contract audit status is tracked in `contracts/README.md` in the app repository.
</Warning>
