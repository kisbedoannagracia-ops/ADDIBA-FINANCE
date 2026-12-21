const signatures = {
  "application/pdf": [0x25, 0x50, 0x44, 0x46, 0x2d],
  "image/jpeg": [0xff, 0xd8, 0xff],
  "image/png": [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a],
};

/**
 * Checks the actual file signature (magic bytes), not the browser-supplied MIME
 * metadata. This is a format check, not malware scanning or document sanitization.
 * @param {Uint8Array | ArrayBuffer | number[] | null | undefined} input
 * @param {string} expectedMime
 * @returns {boolean}
 */
export function isKycFileContentValid(input, expectedMime) {
  const bytes = input instanceof Uint8Array ? input : new Uint8Array(input ?? []);
  const signature = signatures[expectedMime];
  if (!signature || bytes.length < signature.length) return false;
  return signature.every((byte, index) => bytes[index] === byte);
}
