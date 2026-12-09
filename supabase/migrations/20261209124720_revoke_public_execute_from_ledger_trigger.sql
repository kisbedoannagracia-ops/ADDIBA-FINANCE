-- Restrict direct execution of a trigger-only ledger guard.
-- Trigger execution does not require clients to hold EXECUTE on the trigger function.
revoke all on function finance.guard_posting() from public, anon, authenticated;
