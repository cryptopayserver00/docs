---
title: "众筹"
description: "发布公开的加密货币筹款页面，实时追踪筹款进度。"
---

**Crowdfunding** 插件提供一个公开的活动页面，支持者可直接向你店铺的非托管钱包捐助，账单结算后筹款进度会自动更新。

## 配置步骤

<Steps>
  <Step title="创建筹款活动">
    前往 **Plugins -> Crowdfunding**，设置活动标题、描述、目标金额、币种以及可选的起止日期。
  </Step>
  <Step title="配置回馈档位（可选）">
    添加建议的捐助档位或回馈方案，让支持者可以选择预设金额或输入自定义捐助金额。
  </Step>
  <Step title="发布并分享">
    分享公开的活动 URL（由签名 `access_token` 保护）。支持者无需登录即可查看实时进度。
  </Step>
</Steps>

## 公开端点

- `GET /api/crowdfund/find_crowdfund_public` — 获取公开活动详情、筹款目标以及已结算的捐助总额。
- `POST /api/crowdfund/create_crowdfund_invoice` — 创建关联到该活动的捐助账单。

## 结算与追踪

- 每一笔捐助都是带有众筹来源标记（`source_type = crowdfund`）的标准 CryptoPayServer 账单。
- 仅已结算的账单会计入活动进度条。
- 资金直接进入你店铺配置的钱包（若已启用，则进入 CREATE2 充值地址）；CryptoPayServer 不会代你托管或归集资金。
