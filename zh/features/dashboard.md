---
title: "控制台与访问权限"
description: "在一个控制台中统一管理商店、通知、安全设置和团队访问权限。"
---

控制台为您提供按商店隔离的访问视图，用于管理账单、收款请求、拉取支付、出款、报表、钱包和各项设置。应用内通知无需依赖外部服务即可实时呈现商户动态。

## 角色

CryptoPayServer 内置 Owner（所有者）、Manager（管理员）、Employee（员工）和 Guest（访客）角色。您也可以创建自定义角色以实现更精细的权限控制。请仅将钱包、出款、API 密钥和用户管理权限授予受信任的操作人员。

敏感的团队、钱包和出款操作都会记录在商店的[审计日志](/zh/features/audit-log)中，可在 **Settings → Team & access → Audit log** 下查看。

## 账户安全

- TOTP 双因素认证
- 登录验证码校验
- 基于 SMTP 的密码重置
- 使用 `SESSION_SECRET` 进行会话保护
- 针对密钥、出款和角色变更的商店级[操作审计日志](/zh/features/audit-log)

可选的 Telegram 运维告警仅覆盖注册和登录事件。
