import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const html = readFileSync(new URL("../index.html", import.meta.url), "utf8");
const forbidden = [
  /auth\/v1\/token\?grant_type=password/i,
  /localStorage\.setItem\([^\n]*auth-token/i,
  /fallbackLoadFinanceDashboard/i,
  /restFallbackReady/i
];
for (const pattern of forbidden) {
  assert.equal(pattern.test(html), false, `Legacy authentication fallback detected: ${pattern}`);
}
assert.match(html, /supabase\.auth\.signInWithPassword\(/, "Primary Supabase Auth password sign-in must remain present.");
assert.match(html, /supabase\.auth\.mfa\./, "MFA controls must remain present.");
console.log("Finance auth regression checks passed.");
