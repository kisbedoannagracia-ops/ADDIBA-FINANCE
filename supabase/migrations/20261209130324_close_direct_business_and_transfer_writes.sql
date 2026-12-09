-- Prevent clients from bypassing server-side business onboarding and transfer validation.
-- finance-api uses the service role after validating the authenticated user and request.
revoke insert, update on table identity.businesses from anon, authenticated;
revoke insert on table finance.transfer_requests from anon, authenticated;
