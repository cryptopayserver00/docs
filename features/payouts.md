---
title: "Payouts"
description: "Prepare and track outgoing payments from merchant wallets."
---

Payouts support merchant-controlled outgoing payments, including claims originating from Pull Payments. Review the destination, chain, amount, and wallet before submission.

## Operational controls

- Restrict payout access with RBAC.
- Require an internal approval process for material amounts.
- Test new destination networks with a small transfer.
- Keep transaction identifiers in your accounting records.
- Monitor wallet balances and network fees.

<Warning>
Blockchain transactions are generally irreversible. CryptoPayServer cannot recover a payout sent to the wrong address or network.
</Warning>
