import { describe, expect, it } from "vitest";
import { assertAllowedOrigin, buildSigningPayload } from "../src/signing";

describe("wallet signing regression", () => {
  it("keeps the signed chain ID consistent", () => {
    const payload = buildSigningPayload({
      chainId: 31337,
      message: "Approve request",
    });

    expect(payload.domain.chainId).toBe(31337);
    expect(payload.message).toBe("Approve request");
  });

  it("rejects an untrusted origin", () => {
    expect(() =>
      assertAllowedOrigin("https://untrusted.example", [
        "https://wallet.example",
      ])
    ).toThrow();
  });

  it("fails closed when the allowlist is empty", () => {
    expect(() => assertAllowedOrigin("https://wallet.example", [])).toThrow();
  });
});
