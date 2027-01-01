# Security Review Report (`security-review.md` — Sample)

- **Target Repository:** `example-org/wallet-signer-sdk`
- **Reviewed Commit SHA:** `9f4c2a1b8e7d3c6a5f0123456789abcd01234567`
- **Reviewed Flow:** EIP-712 typed-data signing & iframe origin check (`src/signing.ts`)
- **Review Type:** Fixed-Scope Wallet Signing Regression Review ($150 USDC)
- **Turnaround:** < 48h async

## Scope & Boundaries
- **In scope:** `src/signing.ts`, `src/iframeBridge.ts`, signing payload builder, origin allowlist helper.
- **Out of scope:** Full protocol audit, smart contract vaults, deployment infra, live mainnet transactions.
- **Environment:** Node 22, Vitest 2.x, deterministic local fixture (no live RPC).

## Methodology
1. Mapped signing entry points (`buildSigningPayload`, `handleIframeMessage`) and traced where `chainId`, `verifyingContract`, and `origin` enter the payload.
2. Checked fail-open defaults (empty allowlists, missing `chainId`, fallback coercions).
3. Authored minimal regression tests to lock expected invariants and verify failure modes.

## Findings

### [Medium] Fail-open fallback on missing `allowedOrigins`
- **Location:** `src/iframeBridge.ts` (`assertAllowedOrigin`)
- **Impact:** If a consumer initializes the bridge without passing an explicit allowlist, an undefined/empty check can permit unexpected origins to trigger signing prompts.
- **Evidence:** Covered by regression test `rejects an untrusted origin` (expected throw on non-allowlisted origin).
- **Recommendation:** Require a non-empty allowlist explicitly; fail closed (`throw`) when `origin` is missing or not matched.

### [Informational] Chain ID drift between UI state and EIP-712 domain
- **Location:** `src/signing.ts` (`buildSigningPayload`)
- **Impact:** Stale wallet state can sign payloads for a different `chainId` than the active session if not re-validated at call time.
- **Recommendation:** Assert `payload.domain.chainId === expectedChainId` right before invoking the signer.

## Regression Artifacts & Verification
- **Test suite:** `tests/signing.regression.test.ts` (Vitest)
- **Command:** `npx vitest run tests/signing.regression.test.ts`
- **Result:** Reproduction case fails before fix; passes after enforcing strict origin check.

## Limitations
- Static & unit-level regression coverage only; does not guarantee absence of undiscovered defects in unreviewed modules or runtime browser extensions.
