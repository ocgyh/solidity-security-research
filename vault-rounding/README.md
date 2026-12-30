# Vault Rounding - Share Inflation PoC

Reproduction and mitigation of a vault share-inflation / rounding-down bug in an ERC-4626-style share accounting contract.

## Root Cause
- VulnerableVault.deposit() computes mintedShares = (assets * supply) / pool with integer floor division and no virtual offset.
- No revert guard on mintedShares == 0.
- An attacker can deposit 1 wei, donate 100e18 directly to the vault to inflate the exchange rate, and cause a victim's 50e18 deposit to round to 0 shares.

## Fix (FixedVault)
- Virtual share/asset offsets (VIRTUAL_SHARES = 1e3, VIRTUAL_ASSETS = 1) in both deposit() and redeem().
- Explicit require(mintedShares > 0, "zero shares") check.

## Reproduce
```bash
forge test --match-contract VaultRoundingTest -vv
```