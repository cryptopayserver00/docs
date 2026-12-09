---
title: "插件"
description: "官方内置商业插件：Shopify、POS 收银台、支付按钮和众筹。"
---

CryptoPayServer 在 **Plugins** 下内置了多款官方插件。它们与控制台使用相同的非托管支付通道来创建店铺账单。

<CardGroup cols={2}>
  <Card title="Shopify" icon="bag-shopping" href="/zh/plugins/shopify">
    通过 Admin API 凭据和 HMAC Webhook 将 Shopify 订单映射为 CryptoPayServer 账单。
  </Card>
  <Card title="POS 收银台" icon="cash-register" href="/zh/plugins/point-of-sale">
    运行可分享或适配平板设备的 POS 门店收银页面，底层由店铺账单驱动。
  </Card>
  <Card title="支付按钮" icon="hand-pointer" href="/zh/plugins/pay-button">
    在任意位置嵌入固定金额的加密货币支付按钮或可分享的结账链接。
  </Card>
  <Card title="众筹" icon="bullseye" href="/zh/plugins/crowdfunding">
    发布公开筹款活动页面，实时追踪已结算的筹款进度。
  </Card>
</CardGroup>

## 插件状态

| 插件 | 状态 | 工作方式 |
| --- | --- | --- |
| **Shopify** | 可用 | Admin API + 入站 HMAC Webhook → 账单 + 结账链接。详见 [Shopify](/zh/plugins/shopify)。 |
| **Point of Sale** | 可用 | 商户配置公开 POS 页面；买家使用公开访问令牌付款。 |
| **Pay Button** | 可用 | 可嵌入/可分享的支付链接，按固定金额创建账单。 |
| **Crowdfunding** | 可用 | 公开活动页面，围绕筹款目标创建账单。 |
| **WooCommerce** | 暂不可用 | 暂无官方 CryptoPayServer 插件。 |

## 公开访问令牌

POS、Pay Button 和 Crowdfunding 的公开页面使用店铺级的**结账访问令牌**（`?t=` / `access_token`），而非商户 API Key。请将这些链接视为公开支付页面：任何持有 URL 的人都可以按配置的限额创建账单。

公开路由（在处理器中校验令牌）：

- `GET /api/crowdfund/find_crowdfund_public`
- `POST /api/crowdfund/create_crowdfund_invoice`
- `POST /api/paybutton/create_pay_button_invoice`
- `POST /api/pointofsale/create_point_of_sale_invoice`

如需自定义商城或服务端到服务端结账流程，建议优先使用[自定义 API 集成](/zh/integrations/custom-integration)和[签名 Webhooks](/zh/features/webhooks)。
