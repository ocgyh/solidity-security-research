# Transient Storage (EIP-1153) — Credit / Lock Edge Case

## Summary
Demonstrates how transient storage (`tload`/`tstore`) can be abused when per-transaction credit or reentrancy state is not scoped and cleared before external callbacks.

## Run PoC
forge test --match-path transient-storage/test/TransientStorage.t.sol -vv
