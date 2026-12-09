---
title: "生成钱包"
description: "创建新的商店钱包并进行安全备份。"
---

每个商店拥有**一个钱包**。CryptoPayServer 会为该商店生成一组助记词，然后为您启用的区块链派生地址。签名时会从加密的助记词中实时进行 HD 派生——HD 钱包的地址记录中不会单独保留私钥密文。

<Steps>
  <Step title="生成">
    打开商店钱包区域并选择 **Generate mnemonic phrase**。按提示设置钱包密码。
  </Step>
  <Step title="立即备份">
    离线记录助记词。切勿将应用数据库作为您唯一的备份。
  </Step>
  <Step title="启用区块链">
    开启所需的支付方式，然后确认每条链和网络派生出的收款地址。
  </Step>
  <Step title="运行测试">
    创建并支付一张小额测试网账单。在切换到主网前确认结算正常。
  </Step>
</Steps>

<Note>
CryptoPayServer 并非托管服务，您需自行负责钱包恢复和对外交易控制。商店创建钱包后，无法为同一商店创建第二个钱包。
</Note>
