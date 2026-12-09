---
title: "Shopify"
description: "通过 Admin API 和签名 Webhook 将 Shopify 订单创建为 CryptoPayServer 结账账单。"
---

Shopify 插件可将已支付或新创建的 Shopify 订单映射为 CryptoPayServer 账单。请在 **Plugins → Shopify** 中进行配置。

## 前置条件

- 一个自托管的 CryptoPayServer 店铺，并已为目标收款链/币种配置好钱包与支付设置
- 一个拥有 Admin API 权限的 Shopify 自定义应用
- 店铺名称、Admin API 访问令牌以及 API 密钥（用于校验 Webhook HMAC）

## 配置步骤

<Steps>
  <Step title="在 Shopify 中创建自定义应用">
    在 Shopify Admin 中创建一个具有读取订单权限的自定义应用。安装该应用并复制 **Admin API access token** 和 **API secret key**。
  </Step>
  <Step title="在 CryptoPayServer 中保存凭据">
    打开 **Plugins → Shopify**，输入店铺名称（例如 `your-store.myshopify.com` 或 `your-store`），粘贴 Admin API 访问令牌和 API 密钥，选择默认的 `chain_id` / 加密货币并保存。
  </Step>
  <Step title="测试连接">
    在注册 Webhook 之前，点击 **Test connection** 确认 Admin API 访问正常。
  </Step>
  <Step title="注册订单 Webhook">
    点击 **Register webhooks**，使 Shopify 将订单事件推送至你的 CryptoPayServer 主机上的 `POST /api/shopify/webhook`。界面会显示确切的回调 URL。
  </Step>
</Steps>

CryptoPayServer 会使用已保存的 API 密钥对原始请求体校验 `X-Shopify-Hmac-Sha256`。请确保 TLS 终止配置正确，使应用收到的请求体字节与 Shopify 签名时完全一致。

## 订单 → 账单流程

1. Shopify 发送订单 Webhook（或你从已关联的订单手动触发结账）。
2. CryptoPayServer 使用插件默认配置，按订单金额和币种创建店铺账单。
3. 插件保存订单关联记录（Shopify 订单 ID ↔ 账单 `order_id` + 结账 URL）。
4. 将 CryptoPayServer 结账链接分享给买家或跳转至该链接。
5. 建议优先使用你自己的[签名 CryptoPayServer Webhooks](/zh/features/webhooks)，在收到 `invoice.settled` 后将商户订单标记为已支付。

## 运维说明

- 密钥在静态存储时使用 `ENCRYPTION_KEY` 加密；界面仅显示密钥是否已保存。
- 更改 `APP_BASE_URL` 或迁移主机后，请重新注册 Webhook。
- 禁用该插件即可停止根据 Shopify 事件创建新账单。
- 本插件并非 Shopify Payments 支付处理器——CryptoPayServer 仍作为底层结算通道运行。

<Warning>
切勿将 Admin API 令牌粘贴到浏览器端代码或公开代码仓库中。如凭据泄露，请立即在自定义应用中轮换密钥。
</Warning>

对于不使用 Shopify 的纯后端商城，请使用[自定义 API 集成](/zh/integrations/custom-integration)。
