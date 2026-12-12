# ADDIBA shared identity rollout

## Intended account model
- ADDIBA Auth (project `anvbmvrsvulcikkewzrz`) is the only source of end-user email/password credentials.
- The Finance app uses that same session for sign-up, sign-in, password reset, logout and TOTP MFA.
- Finance keeps its own database UUIDs for existing foreign keys. A server-only row in `identity.external_auth_links` maps the verified ADDIBA UUID to a Finance Auth user. When the same email is independently confirmed in both projects and the Finance identity is not already linked, the existing Finance user is reused to preserve records and roles; otherwise a non-login shadow user is provisioned.
- Shadow users use an `@identity.addiba.invalid` address, have no user-chosen password and must never be exposed as a login option.

## Security requirements
- `finance-api` gateway `verify_jwt` is false solely because its handler validates the bearer token with ADDIBA Auth `getUser(token)`. Never remove this handler-side validation.
- Only confirmed ADDIBA email accounts are provisioned into Finance.
- The mapping table is RLS-enabled and grants access only to `service_role`.
- Never use email or user metadata from the request body to identify an account.
- The Finance publishable key remains public; never place a service-role key in browser code.
- KYC signed uploads continue to use the Finance Storage project and signed upload tokens.
- The Finance API must preserve AAL2 checks for sensitive administration. TOTP enrollment is now on the central ADDIBA account.

## Existing Finance administrator migration
Never copy administrator roles by email alone. The backend may reuse a legacy Finance Auth user only when its email is confirmed in Finance, the exact same email is confirmed in ADDIBA, and that Finance UUID is not already linked to another ADDIBA identity. This preserves that user's existing roles without transferring them to a different account. Central ADDIBA TOTP must still be enrolled and verified for AAL2.

## Deployment sequence
1. Review and merge this backend PR and the public frontend PR together.
2. Deploy `finance-api` with `verify_jwt=false` only after confirming handler-side ADDIBA token validation is present.
3. Confirm the central ADDIBA Auth email confirmation and redirect URLs include the Finance GitHub Pages origin.
4. Verify signup with two different email addresses, confirmation, login, password reset, logout, per-user isolation, MFA/AAL2, and KYC signed uploads.
5. Manually migrate the founder/admin mapping after ownership is verified.
6. Do not enable real payments or money movement as part of this identity change.

## Rollback
Revert the frontend and function together. Do not remove mapping rows or Finance shadow users until all dependent Finance records and audit references have been reviewed.
