---
title: "出款"
description: "从商户钱包准备并追踪对外付款，支持 Tron 多签提案。"
---

出款（Payouts）支持由商户控制的对外付款，包括来自拉取支付（Pull Payments）的领取申请。提交前请仔细核对目标地址、区块链网络、金额和付款钱包。

## 状态流转

| 状态 | 含义 |
| --- | --- |
| **Awaiting Approval** | 已创建，等待内部审批步骤 |
| **Awaiting Payment** | 已审批（或自动审批）；准备发起链上转账或多签提案 |
| **In Progress** | 已关联交易哈希或已创建多签提案，正在验证链上确认 |
| **Completed** | 链上转账已验证并记录完成 |
| **Cancelled** | 在完成前已取消 |

目前典型的手动操作路径：

1. 创建一笔出款（或接受由拉取支付领取申请生成的出款）。
2. 当状态为 **Awaiting Approval** 时执行审批。
3. 按照商店的出款执行模式发起付款（见下文）。
4. CryptoPayServer 在链上验证交易后，将出款状态更新为 **Completed**。

拉取支付退款在收款方提交目标地址后，同样遵循上述出款状态流转。详见[退款](/zh/features/pull-payments/refunds)。

## 执行模式

在 **Settings → Payout** 下按链 / 网络配置 **Payout execution mode**（出款执行模式）。

| 模式 | 行为 |
| --- | --- |
| **EOA**（默认） | 打开商店钱包的 **Send** 流程，使用加密密钥广播交易并关联 `tx` |
| **Multisig**（Tron） | **Propose multisig** 基于 Tron Account Permission 构建未签名转账，收集签名后执行 **Broadcast** |

### Tron Account Permission 多签

1. 将模式设为 **Multisig**，配置 permission id（通常 Active = `2`）、签名阈值（threshold）以及可选的签名者地址清单。
2. 在状态为 **Awaiting Payment** 的 Tron 出款上选择 **Propose multisig**（未指定 `from_address` 时默认使用商店的 Tron 金库地址）。
3. 在 Payouts 页面打开 **Tron multisig proposals**，使用保存在 CryptoPayServer 钱包中的各个所有者密钥进行签名，达到阈值后点击 **Broadcast**。
4. 广播后会关联 `tx`，并将出款保持在 **In Progress** 状态，直到 Blockscan 确认后转为 **Completed**。

链上的 Account Permission 始终具有最终权威性；设置中的签名者清单仅用于界面引导。

其他区块链保持使用 EOA Send 路径。当前版本尚未接入 Safe / EVM 多签。

## 自动加密货币发送器

在 **Settings → Payout** 下，每条链均可启用 **EOA auto-send (broadcast)**：

| 设置 | 行为 |
| --- | --- |
| **Enable EOA auto-send** | `auto_send=1` — 定时任务可自动广播 |
| **Payout mode** | 必须为 **EOA**（多签绝不会自动广播） |
| **Threshold (USD)** | 仅处理法币金额 `amount ≥ threshold` 的出款（0 = 全部） |
| **Interval / fee block target** | 预留用于调度/手续费提示；worker 大约每 2 分钟运行一次 |

`schedule_payout_auto_send` 会加载商店收款热钱包，领取没有 `tx` 的 `Awaiting Payment` 记录，通过 `WEB3.sendTransaction` 广播并关联 `tx`，链上校验成功后标记为 **Completed**（否则保留为 **In Progress** 等待 Confirm paid）。该功能要求出款记录具有非空的 `crypto_amount`。托管紧急暂停（Escrow emergency pause）仍会阻止来源于托管的出款。

## 运营风控

- 使用 RBAC（`ManagePayouts`）限制出款访问权限。
- 对大额出款强制执行内部审批流程。
- 向新目标网络付款前先进行小额测试转账。
- 在财务账目中保留交易哈希/标识符。
- 监控钱包余额与网络手续费（在 Tron 上发送 TRC20 时请确保具备充足的 Energy / TRX）。

## 可扩展性（执行器）

审批与执行保持解耦。集成方应基于 `payout_status` 和经过验证的 `tx` 字段来驱动自动化逻辑，而非绑定到特定的签名实现。

- **EOA** — 手动 Send（已上线）；当 `auto_send=1` 时支持可选的定时任务自动发送
- **Multisig** — Tron Account Permission 提案 → 签名 → 广播（已上线；绝不自动发送）

<Warning>
区块链交易通常是不可逆的。如果出款被发送到错误的地址或网络，CryptoPayServer 无法为您追回资金。
</Warning>
