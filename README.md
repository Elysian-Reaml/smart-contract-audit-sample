# Sample Smart Contract Audit: Solidity Vault PoC

SAMPLE / self-built lab, not client work.

I built an intentionally vulnerable Solidity share vault and proved two
fund-loss flaw classes with local Foundry tests:

1. **First-depositor share-price inflation** — a 5,000-token lab deposit
   received 0 shares.
2. **Unprotected asset rescue function** — the full 1,000-token test balance
   was drained.

The 6-page report (`smart-contract-sample.pdf`) shows scope, method, exact
balances, reproduction, remediation, and a retest plan. Fictional token and
accounts only; nothing was deployed.

## Contents

- `src/LabVault.sol` — the intentionally vulnerable lab vault
- `test/LabVault.t.sol` — Foundry PoC tests proving both flaws
- `smart-contract-sample.pdf` — full sample audit report

## Run the PoCs

```bash
forge test -vv
```
