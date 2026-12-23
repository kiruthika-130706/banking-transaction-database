# Database Design Notes

## Relationships

- One customer can own multiple accounts (1:N).
- Each account belongs to one branch (N:1).
- Each account has one account type (N:1).
- An account can have many transactions (1:N).
- A transfer transaction optionally references a destination account.
- Audit log rows store JSONB snapshots and are intentionally not foreign-keyed
  to business rows so DELETE operations can still be audited.

## Normalization rationale

Customer contact and identity attributes are stored once in `customers`.
Branch attributes are stored in `branches`, and product rules such as minimum
balance are stored in `account_types`. `accounts` references those entities.
Transactions reference account IDs and store transaction-specific facts.
This avoids repeating customer, branch, and account-type descriptions in the
transaction ledger and supports 3NF.

## Concurrency approach

`SELECT ... FOR UPDATE` serializes updates to the same account row. Transfers
lock both account rows in ascending account ID order to reduce deadlock risk.
The unique `idempotency_key` constraint is the database-enforced duplicate
request guard. Balance updates and ledger insertion execute in one transaction.

For robust client-facing retry semantics, callers must reuse an idempotency key
for retries and treat a unique-key conflict as the already-processed request.
