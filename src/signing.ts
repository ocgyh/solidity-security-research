export interface SigningInput {
  chainId: number;
  message: string;
}

export interface SigningPayload {
  domain: {
    chainId: number;
  };
  message: string;
}

export function buildSigningPayload(input: SigningInput): SigningPayload {
  if (!Number.isInteger(input.chainId) || input.chainId <= 0) {
    throw new Error("Invalid chainId");
  }

  return {
    domain: { chainId: input.chainId },
    message: input.message,
  };
}

export function assertAllowedOrigin(
  origin: string | undefined,
  allowlist: string[]
): void {
  if (!allowlist.length) {
    throw new Error("Origin allowlist must not be empty");
  }
  if (!origin || !allowlist.includes(origin)) {
    throw new Error(`Untrusted origin: ${String(origin)}`);
  }
}
