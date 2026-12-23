-- Run these checks from psql. For true concurrency, open TWO terminal sessions
-- connected to banking_db and execute the indicated CALLs at nearly the same time.
-- Both sessions should use the same idempotency key for the same logical request.

-- Session A and Session B (same UUID): only one ledger row should exist.
CALL post_account_transaction(
  1,'DEPOSIT',25.00,'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'::uuid
);
SELECT count(*) AS rows_for_key
FROM transactions
WHERE idempotency_key = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'::uuid;

-- Invalid amount: expected exception.
-- CALL post_account_transaction(1,'DEPOSIT',-10,'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'::uuid);

-- Insufficient funds: expected exception (choose amount above current balance).
-- CALL post_account_transaction(1,'WITHDRAWAL',999999999,
--   'cccccccc-cccc-4ccc-8ccc-cccccccccccc'::uuid);

-- Inactive/missing account: expected exception.
-- CALL post_account_transaction(999999,'DEPOSIT',10,
--   'dddddddd-dddd-4ddd-8ddd-dddddddddddd'::uuid);

-- Transfer validation: expected exception for same source and destination.
-- CALL post_account_transaction(1,'TRANSFER',10,
--   'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee'::uuid,1);
