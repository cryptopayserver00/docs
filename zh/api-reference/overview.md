---
title: "API 参考"
description: "CryptoPayServer 面向商户、结账、托管、付款、Webhook、插件和报表的完整 OpenAPI 3.0.3 接口参考。"
---

CryptoPayServer 的 OpenAPI 规范涵盖所有面向商户和结账流程的端点。账户认证/双因素认证（2FA）、RBAC 角色管理、钱包私钥操作以及内部定时任务路由均刻意排除在外。

## 认证模式

OpenAPI 规范中的每个端点都声明了其接受的认证方案：

| 方案 | 请求头 / 参数 | 典型用途 |
| --- | --- | --- |
| **店铺 API Key** (`ApiKeyAuth`) | `X-API-Key: cps_...` | 服务端到服务端创建账单、订单状态轮询、托管释放/退款、CREATE2 归集任务入队 |
| **公开访问令牌** (`AccessTokenQuery`) | `?access_token=...` | 结账页面、付款请求（Payment Requests）、拉取付款（Pull Payments）、支付按钮（Pay Buttons）、POS 收银台和众筹页面 |
| **会话 Cookie** (`SessionCookie`) | 已认证的浏览器会话 | 店铺运营操作（付款审批、多签提案、Webhook 管理、财务报表、审计日志） |

### 店铺 API Key 权限

| 权限 ID | 权限范围 | 支持的端点 |
| --- | --- | --- |
| `1` | 查看账单 | `find_invoice_by_order_id`, `find_escrow_reconciliation` |
| `2` | 创建账单 | `create_invoice`, `find_invoice_by_order_id`, `find_escrow_reconciliation` |
| `3` | 修改账单 | `release_invoice_escrow`, `refund_invoice_escrow`, `create_deposit_sweep_job` |

## 包含的 API 分组

1. **账单（Invoices）** — 创建账单、按 `order_id` 或 `id` 查询、按来源列出、从付款请求创建账单。
2. **托管（Escrow）** — 释放托管资金、发起退款，以及查询托管对账报表。
3. **CREATE2 归集（CREATE2 Sweeps）** — 将归集任务加入队列、执行热钱包归集，以及发起/签名/广播多签归集。
4. **付款请求（Payment Requests）** — 创建、列出、查看和更新可复用的付款请求链接。
5. **拉取付款与付款（Pull Payments & Payouts）** — 创建拉取付款、提交付款申领、审批/更新付款，以及执行多签付款流程。
6. **插件（POS / Pay Button / Crowdfund）** — 通过嵌入式按钮、POS 终端和众筹活动创建结账账单。
7. **Webhooks** — 管理店铺 Webhook、触发测试推送、查看推送日志以及重试失败的推送。
8. **报表与审计（Reporting & Audit）** — 查询店铺财务报表和操作审计日志。
9. **实用工具（Utilities）** — 汇率查询、网络同步状态以及服务健康检查。

## 响应结构

```json
{
  "result": true,
  "message": "",
  "data": {}
}
```

- 业务校验错误可能返回 HTTP `200`，同时包含 `"result": false` 和可读的 `message`。
- 认证或权限失败返回 HTTP `401` 或 `403`。
- 触发速率限制的请求返回 HTTP `429`。

## OpenAPI 规范文件

机器可读的 OpenAPI 3.0.3 文件位于 `/openapi.yaml`，可直接导入 Mintlify、Scalar、Postman 或 Insomnia 中使用。
