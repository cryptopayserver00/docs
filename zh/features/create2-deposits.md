---
title: "CREATE2 充值"
description: "通过 DepositFactory 克隆合约为每张账单生成确定性充值地址。"
---

CryptoPayServer 可以使用 CREATE2 为**每张账单签发唯一的充值地址**，同时保留经典的**固定商店地址**模式供选择。

## 模式

| `deposit_mode` | 行为 |
| --- | --- |
| `fixed` | 账单使用支付设置中的商店钱包地址（保持不变） |
| `create2` | 账单收款地址为 `predict(factory, salt=keccak(storeId, orderId))` |

如果选择了 CREATE2 但缺少 factory / implementation / treasury 配置，创建账单时会**回退到 fixed 模式**，并在账单事件日志中记录原因。

## 合约

合约源码位于应用仓库的 `contracts/deposit/` 目录下：

- `DepositReceiver.sol` — 克隆目标合约；金库（treasury）可调用 `sweepToken` / `sweepNative`
- `DepositFactory.sol` — EIP-1167 CREATE2 工厂合约，提供 `predictDeposit` / `deployDeposit`

### 应用内一键部署（推荐）

1. 连接 Tron 钱包，并为当前网络（Nile 或主网）启用 Tron 支付设置。
2. 打开 **Store settings → Escrow**。
3. 点击 **Preview deploy**，核对部署者 / 金库 / 合约信息。
4. 输入账户密码 + 钱包密码确认。
5. CPS 将先部署 `DepositReceiver`，再部署 `DepositFactory(implementation, treasury)`，并将这三个地址写入托管设置（可选自动切换充值模式为 CREATE2）。

字节码打包自 `contracts/deposit`（`src/lib/create2/artifacts/deposit.json`）。修改合约后，请重新编译产物再重新部署。

### 手动部署

1. 部署 `DepositReceiver` 实现合约（暂不初始化）
2. 部署 `DepositFactory(implementation, treasury)`
3. 将 factory、implementation 和 treasury 地址粘贴到 **Store settings → Escrow**

链下地址预测使用与工厂合约相同的 EIP-1167 init code hash。Tron 展示地址是由 20 字节 CREATE2 结果派生的 Base58 `T…` 地址。

## 监控

在创建 CREATE2 账单时，CryptoPayServer 会调用 Blockscan 的 `bulkStoreUserWallet` 注册预测地址，从而使 `schedule_blockscan` 能够像处理固定地址一样匹配 TRC20/TRX 入账。

支持反事实（Counterfactual）充值：用户可以在 `deployDeposit` 执行之前直接向该地址转入 USDT，随后再由金库（或队列任务）统一执行部署 + 归集。

## 归集任务

```bash
curl -X POST "https://pay.example.com/api/invoice/create_deposit_sweep_job" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: cps_your_store_key" \
  -d '{ "store_id": 1, "order_id": 1042 }'
```

该接口会向 `deposit_sweep_jobs` 队列写入一条记录（状态为 `deploy_required` 或 `pending`）。对于 CREATE2 账单，托管**释放**默认也会将相同的归集任务加入队列（`queue_sweep`）。

### 广播（EOA 金库）

当 CREATE2 的 **treasury** 为商店的 Tron 收款钱包时，操作人员可以直接在账单的 Escrow 面板点击 **Broadcast CREATE2 sweep**，或调用以下接口：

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

该操作会先执行 `DepositFactory.deployDeposit(salt)`（若已部署则幂等跳过），将 `deposit_deployed=1`，然后调用 `DepositReceiver.sweepToken(token, 0)`。

启用 **Store settings → Escrow → Auto-sweep CREATE2 deposits** 后，`schedule_deposit_sweep_auto`（worker 每 2 分钟运行一次）会以相同方式自动执行队列中的归集任务。自动归集要求 `treasury ==` 商店 Tron 收款地址。

### 多签金库（Account Permission）

当金库为 Tron 多签地址（而非商店热钱包）时，请使用账单的 Escrow 面板：

1. **Propose multisig sweep** — 构建未签名的 `deployDeposit` 或 `sweepToken` 交易（permission id / threshold 取自 **Settings → Payout → Tron**）
2. 收集签名（`sign_multisig_deposit_sweep`）
3. **Broadcast** — 部署成功后，继续发起归集步骤的多签提案

```bash
curl -X POST "https://pay.example.com/api/invoice/propose_multisig_deposit_sweep" \
  -H "Content-Type: application/json" \
  -d '{ "store_id": 1, "order_id": 1042 }'
```

签名 / 广播 API 与出款多签保持一致（`sign_multisig_deposit_sweep`、`broadcast_multisig_deposit_sweep`）。对账接口返回的数据中包含 `sweepProposals`。

## 托管

CREATE2 仅改变**资金的接收地址**。结算后的[托管](/zh/features/escrow)暂存 → 释放 / 退款流程依然适用。释放会记录 20/80 分账出款；归集则在出款发送前将代币从充值克隆合约转移至金库。

## 安全与信任模型

- Salt 为 `keccak256(storeId, orderId)`。账单 `order_id` 全局唯一且 `deposit_salt` 建有唯一索引，创建时会拒绝任何冲突。
- **Tron CREATE2 前缀为 `0x41`（TIP-26），而非以太坊的 `0xff`。** 工厂合约的 `predictDeposit` 与 CPS 链下预测必须一致；使用 `0xff` 的工厂合约在调用 `deployDeposit` 时会因 `address mismatch` 而回滚。
- 仅工厂合约的 **treasury** 可以归集克隆合约资金或轮换金库地址（`setTreasury`）。建议优先使用多签金库。
- 克隆合约仅初始化一次；无升级代理，也无链上暂停机制。如需运营冻结，请使用商店的 **Emergency pause escrow payouts**。
- 在主网放量前，请务必对照链上 `DepositFactory.predictDeposit` 校验预测地址，并在 Nile 测试网上运行一次 `deployDeposit` 冒烟测试。详见[运维手册](/zh/deployment/escrow-ops-runbook)。

<Warning>
在 Tron 上执行合约部署和 TRC20 归集需要消耗 Energy/Bandwidth。升级 CREATE2 字节码后，请使用 **Force redeploy** — 基于旧版 `0xff` 工厂创建的账单无法由新版 `0x41` 工厂归集。第三方合约审计状态记录在应用仓库的 `contracts/README.md` 中。
</Warning>
