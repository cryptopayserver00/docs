---
title: "产品导览"
description: "从商店设置到确认结算，完整了解一笔支付的流转过程。"
---

<Steps>
  <Step title="保护您的账户">
    注册账户，按要求验证登录验证码，并启用 TOTP 双重认证（2FA）。为团队成员分配 Owner、Manager、Employee、Guest 或自定义角色。
  </Step>
  <Step title="创建商店">
    设置商店名称、默认货币、结账偏好、邮件设置和通知行为。
  </Step>
  <Step title="添加支付方式">
    生成或导入钱包，然后在支付设置中启用所需的区块链以及主网或测试网。如需使用 Lightning，请单独配置 Lightning 后端。
  </Step>
  <Step title="创建账单">
    输入金额、货币、区块链以及可选的买家或通知信息。CryptoPayServer 会记录价格和收款目标地址。
  </Step>
  <Step title="接收结算更新">
    定时任务工作进程会通过 Blockscan 检查链上支付，并通过您的后端检查 Lightning 支付。控制面板、报告、通知和 Webhook 均会反映最终状态。
  </Step>
</Steps>
