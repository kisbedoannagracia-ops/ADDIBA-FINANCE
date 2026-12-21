import assert from "node:assert/strict";
import { isKycFileContentValid } from "../supabase/functions/finance-api/file-validation.mjs";

assert.equal(isKycFileContentValid(Uint8Array.from([0x25,0x50,0x44,0x46,0x2d,0x31]), "application/pdf"), true);
assert.equal(isKycFileContentValid(Uint8Array.from([0xff,0xd8,0xff,0xe0]), "image/jpeg"), true);
assert.equal(isKycFileContentValid(Uint8Array.from([0x89,0x50,0x4e,0x47,0x0d,0x0a,0x1a,0x0a]), "image/png"), true);
assert.equal(isKycFileContentValid(Uint8Array.from([0x25,0x50,0x44,0x46,0x2d]), "image/png"), false);
assert.equal(isKycFileContentValid(Uint8Array.from([0x00,0x00,0x00,0x00,0x00]), "application/pdf"), false);
assert.equal(isKycFileContentValid(new Uint8Array(), "application/pdf"), false);
assert.equal(isKycFileContentValid(Uint8Array.from([0xff,0xd8]), "image/jpeg"), false);
assert.equal(isKycFileContentValid(Uint8Array.from([0x25,0x50,0x44,0x46,0x2d]), "application/x-msdownload"), false);

console.log("KYC file-signature regression checks passed.");
