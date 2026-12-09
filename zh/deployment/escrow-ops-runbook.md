---
title: "托管运维手册"
description: "托管 + CREATE2 + Tron 多签的 Nile 演练、主网检查清单、能量管理、多签轮换与紧急暂停指南。"
---

本手册涵盖 CryptoPayServer 结合 CREATE2 充值与 Tron Account Permission 付款的托管运维流程。CREATE2 的 **deployDeposit / sweepToken** 既可以从账单界面广播（`execute_deposit_sweep_job`），也可以在开启 **Auto-sweep** 且国库地址等于店铺 Tron 热钱包时通过定时任务自动执行。多签国库则在同一面板上使用 **Propose multisig sweep** → 签名 → 广播。托管*付款*可使用 **Settings → Payout → Enable EOA auto-send**（热钱包自动广播），或保持手动/多签模式。

## Nile 端到端演练

1. **店铺配置** — 启用托管；设置 `platform_fee_bps=2000`；填入平台地址；可选开启受益人白名单并添加一个 Nile 测试学校地址；确认紧急暂停处于关闭状态。
2. **CREATE2** — 在 Nile 上预览并确认部署（升级字节码时勾选 **Force redeploy**）。确认工厂合约使用 Tron CREATE2 前缀 `0x41`。将充值模式切换为 `create2`。在大规模使用前，先用一笔极小额账单冒烟测试一次 `deployDeposit`（Broadcast CREATE2 sweep）。
3. **付款模式** — 前往 Settings → Payout → Tron → Multisig（配置 permission id、阈值、签名人清单），或在简化演练中保持 EOA 模式。
4. **创建账单** — 使用白名单中的 `beneficiary_address` 创建账单；确认 `deposit_mode=create2` 并生成了预测地址。
5. **支付** — 向充值地址发送 Nile USDT；等待结算完成 → 进入 `escrow.held`。
6. **释放** — 携带 `release_id` 调用 `POST /api/invoice/release_invoice_escrow`；预期触发 `escrow.released` + `split.completed`、生成两条 Awaiting Payment 付款记录以及一条 `deposit_sweep_jobs` 记录。
7. **归集** — EOA 模式：点击 **Broadcast CREATE2 sweep**（或等待 Auto-sweep）。多签国库：**Propose multisig sweep** → 签名 → 广播部署交易，再提议/签名/广播归集交易。确认 `deposit_sweep_jobs.job_status=completed`。
8. **付款** — 开启 EOA auto-send 自动发送平台/受益人款项，或使用钱包 Send / Propose multisig → 签名 → 广播。
9. **退款路径** — 在第二笔处于 held 状态的账单上，携带 `refund_id` 调用 `POST .../refund_invoice_escrow`（先部分退款再全额退款）；检查 `refund.completed` / `escrow.refunded`。可选在已释放账单上演练**释放后退款**（`allow_post_release=1`）。
10. **对账** — 调用 `GET /api/invoice/find_escrow_reconciliation?store_id=&order_id=`，确认「充值 → 归集 → `sweepProposals` → 分账/退款 → 付款交易」全链路一致。

## 演练记录模板

每次 Nile / 主网预演可复制以下表格记录：

| 字段 | 值 |
| --- | --- |
| 日期 / 操作人 | |
| 网络 | Nile / Mainnet |
| store_id / order_id | |
| 充值地址 / salt | |
| factory / treasury | |
| 付款交易哈希 | |
| Release id / escrow.released webhook | |
| 归集任务 id / 状态 | |
| 部署交易 / 归集交易（或多签提案 id） | |
| 平台 / 受益人付款交易哈希 | |
| 托管中退款 id（如有） | |
| 释放后退款 id（如有） | |
| 是否已附对账 JSON | Y/N |
| 备注 / 能量问题 | |

## 主网小额上线检查清单

- [ ] 已设置 `DISABLE_PUBLIC_REGISTRATION=true`（或等效配置）以及 CSRF / Cookie 密钥
- [ ] `yarn validate:env` 与 `yarn secrets:audit-api-keys` 检查无异常
- [ ] 托管设置：费率 bps、平台地址已核对，生产学校受益人白名单已强制启用
- [ ] CREATE2 预测地址已与链上 `DepositFactory.predictDeposit` 交叉验证
- [ ] 已为部署合约 + TRC20 归集 + 付款备足 Tron 能量 / TRX
- [ ] 多签 Account Permission 已在阈值 ≥ 2 条件下完成测试
- [ ] 已订阅 Webhook：`escrow.*`、`split.completed`、`refund.completed`、`payout.completed`
- [ ] 已完整记录一次 Nile 演练（使用上方模板）；随后完成一笔不超过约定测试额度的主网账单
- [ ] 已完成合约自审并查阅 [AUDIT_SCOPE.md](../../../cryptopayserver/contracts/AUDIT_SCOPE.md)；第三方审计状态已记录于 `contracts/README.md`
- [ ] 值班人员知晓紧急暂停开关位置；API Key 已按最小权限分配（仅在必要处授予 Modify invoices）
- [ ] 已充分了解释放后退款流程（[释放后退款](/zh/features/post-release-refunds)）

## 能量与带宽（Tron）

- 确保**国库（treasury）**以及**热钱包 / 多签账户**始终留有足够用于能量消耗或租赁的 TRX。
- CREATE2：每个网络需一次性预算 `DepositReceiver` + `DepositFactory` 的部署能量，随后按每笔账单预算 `deployDeposit` + `sweepToken` 能量。
- 付款：USDT TRC20 转账需要消耗能量；发送失败通常是因为能量耗尽，而非金额错误。

## 多签签名人变更

1. 先在链上更新 Account Permission（以链上为准）。
2. 再更新 Settings → Payout → Multisig 中的阈值与签名人清单（仅影响 UI 展示）。
3. 权限变更后切勿广播变更前已部分签名的提案——请取消或重建提案。
4. 如有必要，轮换变更窗口期间共享过的店铺 API Key。

## 紧急暂停

使用 **Store settings → Escrow → Emergency pause escrow payouts**：

- 阻止**释放**操作（不再生成新的分账付款）
- 阻止**托管付款**向 In Progress / Completed 状态流转（平台 / 受益人 / 退款）
- **不会**停止创建新账单或结算进入托管状态
- 故障恢复后关闭该开关，并手动核对未完成的提案

辅助措施：可将托管设为关闭（`enabled=off`）以停止新的资金托管；保持 Automated Crypto Sender 处于骨架状态（其永远不会广播交易）。

## Salt 与白名单

- Salt = `keccak256(storeId, orderId)`；`order_id` 全局唯一，且 `deposit_salt` 具有唯一索引。
- 切勿复用商户 `order_id`。
- 强制启用白名单后，创建账单与释放操作都会拒绝未知的受益人地址。

## 对账查询

```bash
curl -s "https://pay.example.com/api/invoice/find_escrow_reconciliation?store_id=1&order_id=1042" \
  -H "X-API-Key: cps_your_store_key"
```

在单个对象中返回充值记录、归集任务、释放/退款金额、托管付款、多签提案以及账单事件。
