# Test Cases

Run successful cases against a fresh database, then inspect balances and ledger.

| Case | Input | Expected result |
|---|---|---|
| Deposit | Active account, positive amount, new UUID | Balance increases; one SUCCESS ledger row |
| Withdrawal | Active account, amount within balance | Balance decreases; one SUCCESS ledger row |
| Transfer | Two active accounts, sufficient source balance | Source decreases, destination increases |
| Duplicate retry | Reuse a previously used idempotency UUID | No second ledger row |
| Zero/negative amount | Amount <= 0 | Exception |
| Insufficient funds | Withdrawal/transfer above balance | Exception; no partial balance change |
| Missing account | Unknown account ID | Exception |
| Frozen account | Deposit/withdrawal on frozen account | Exception |
| Same-account transfer | Source equals destination | Exception |
| Audit | Update account balance | Audit row with old and new JSONB |
| Rollback | Begin, update, rollback | Original balance restored |

For the duplicate race test, open two psql sessions and submit the same
idempotency key concurrently. Confirm that only one transaction row exists.
