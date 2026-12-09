---
title: "POS 收银台"
description: "创建可分享或适配平板设备的 POS 门店收银页面，底层由 CryptoPayServer 账单驱动。"
---

**Point of Sale (POS)** 插件可让商户无需自建后端，即可为线下柜台、快闪店或简易数字商品目录运行公开结账页面。

## 前置条件

- 一个至少启用了一个钱包和支付设置（主网或测试网）的店铺。
- 可用的价格来源，以便将法币价格准确换算为加密货币金额。

## 配置步骤

<Steps>
  <Step title="打开 Plugins -> Point of Sale">
    在你的店铺下创建一个新的 POS 应用，设置标题、显示币种以及视图样式（数字键盘、商品网格或购物车）。
  </Step>
  <Step title="配置商品与小费">
    添加带有价格和可选描述的商品目录，或为柜台结账启用自定义金额与小费功能。
  </Step>
  <Step title="分享公开 POS 链接">
    复制生成的公开链接。该 URL 携带绑定到该 POS 应用的签名**访问令牌**（`?t=` / `access_token`）——不会向浏览器暴露商户 API Key。
  </Step>
</Steps>

## 结账流程

1. 顾客在公开 POS 页面上选择商品或输入金额。
2. 页面携带 POS 的 `access_token` 调用 `POST /api/pointofsale/create_point_of_sale_invoice`。
3. CryptoPayServer 创建标准店铺账单并跳转至托管结账页面。
4. 链上（或闪电网络）付款完成后，账单自动结算并触发已配置的店铺 [Webhooks](/zh/features/webhooks) 或邮件规则。

## 安全说明

- 请将公开 POS URL 视为支付入口：任何持有该链接的人都可以为你的店铺创建新账单，但无法查看店铺设置或提取资金。
- 如需服务端到服务端商城或自定义订单 ID，请改用[自定义 API 集成](/zh/integrations/custom-integration)。
