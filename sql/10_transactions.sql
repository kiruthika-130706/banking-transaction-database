
BEGIN;
CALL post_account_transaction(
  1,'DEPOSIT',500.00,'11111111-1111-4111-8111-111111111111'::uuid
);
COMMIT;

BEGIN;
SAVEPOINT before_withdrawal;
CALL post_account_transaction(
  1,'WITHDRAWAL',200.00,'22222222-2222-4222-8222-222222222222'::uuid
);

ROLLBACK TO SAVEPOINT before_withdrawal;

ROLLBACK;


BEGIN;
UPDATE accounts SET balance = balance + 999999 WHERE account_id = 1;
ROLLBACK;
