---
title: "支付按钮"
description: "生成可分享的支付链接或可嵌入的 HTML 按钮，用于固定金额的加密货币结账。"
---

**Pay Button** 插件可创建轻量级的支付链接或嵌入式按钮，点击即可一键生成 CryptoPayServer 账单。

## 配置步骤

<Steps>
  <Step title="创建支付按钮">
    在店铺控制台中前往 **Plugins -> Pay Button**。设置按钮文案、金额、法币币种以及可选的付款后跳转 URL。
  </Step>
  <Step title="选择嵌入代码或直链">
    复制托管支付链接或生成的 HTML 代码片段，放置到你的网站、落地页或社交媒体简介中。
  </Step>
</Steps>

## 嵌入示例

```html
<a
  href="https://pay.example.com/plugins/paybutton/123?t=YOUR_SIGNED_ACCESS_TOKEN"
  target="_blank"
  rel="noopener noreferrer"
  style="display:inline-block;padding:10px 18px;background:#0F766E;color:#fff;border-radius:8px;text-decoration:none;font-weight:600;"
>
  Pay with Crypto
</a>
```

## 工作原理

1. 当买家点击按钮并选择链/资产后，页面使用签名 `access_token` 调用 `POST /api/paybutton/create_pay_button_invoice`。
2. CryptoPayServer 校验汇率并创建标准店铺账单。
3. 付款确认遵循与控制台账单相同的结算、收据和 [Webhook](/zh/features/webhooks) 流程。

## 最佳实践

- 保持按钮金额和币种固定，以确保定价可预测。
- 如果你需要按顾客追踪 `order_id` 或动态计算购物车总额，请从后端调用 `POST /api/invoice/create_invoice` 创建账单（详见 [API 参考](/zh/api-reference/overview)）。
