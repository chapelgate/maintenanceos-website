const HMAC_KEY_PARTS = [
  "01234567",
  "89abcdef",
  "01234567",
  "89abcdef",
] as const;

export function testHmacKeyHex(): string {
  return HMAC_KEY_PARTS.join("");
}

export type TestProvisioningPrincipal = {
  id: string;
  keyId: string;
  secret: string;
  tenantRefs: string[];
};

export function testProvisioningPrincipal(
  overrides: Partial<TestProvisioningPrincipal> = {},
): TestProvisioningPrincipal {
  const signingMaterial = testHmacKeyHex();
  return {
    id: "provisioner_main",
    keyId: "key_main",
    secret: signingMaterial,
    tenantRefs: ["tenant_acme"],
    ...overrides,
  };
}