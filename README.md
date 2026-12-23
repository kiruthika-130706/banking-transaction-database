# Banking Transaction & Account Management Database

A PostgreSQL-only database project demonstrating relational design, banking ledger
operations, PL/pgSQL routines, triggers, audit logging, reporting views,
transaction control, concurrency safeguards, and query tuning.

## Requirements

- PostgreSQL 13+ (PostgreSQL 15+ recommended)
- `psql` command-line client or pgAdmin
- Permission to create a database

The project uses PostgreSQL's built-in `gen_random_uuid()` function.

## Setup

From a terminal, run the database creation script while connected to the default
`postgres` database:

```bash
psql -U postgres -d postgres -f sql/01_create_database.sql
```

Then run the remaining scripts in order:

```bash
psql -U postgres -d banking_db -f sql/02_create_tables.sql
psql -U postgres -d banking_db -f sql/03_constraints_indexes.sql
psql -U postgres -d banking_db -f sql/04_sample_data.sql
psql -U postgres -d banking_db -f sql/05_functions.sql
psql -U postgres -d banking_db -f sql/06_procedures.sql
psql -U postgres -d banking_db -f sql/07_triggers_audit.sql
psql -U postgres -d banking_db -f sql/08_views.sql
psql -U postgres -d banking_db -f sql/09_queries.sql
```

Transaction and concurrency examples are intentionally separate because some
statements are expected to raise errors or be run in multiple sessions:

```bash
psql -U postgres -d banking_db -f sql/10_transactions.sql
psql -U postgres -d banking_db -f sql/11_concurrency_testing.sql
psql -U postgres -d banking_db -f sql/12_performance_analysis.sql
```

## Data volume

The sample script creates:
- 4 branches
- 3 account types
- 1,000 customers
- 1,000 accounts (one per customer)
- 10,000 historical sample transaction rows

Verify:

```sql
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM accounts;
SELECT COUNT(*) FROM transactions;
```

## Main design decisions

- Primary keys use identity columns.
- Foreign keys enforce customer/account/branch relationships.
- Monetary values use `NUMERIC`, not floating-point types.
- `CHECK` constraints restrict statuses, positive amounts, and nonnegative balances.
- Unique email, phone, account number, transaction reference, and idempotency key
  constraints prevent duplicate identifiers.
- `post_account_transaction` locks affected account rows with `FOR UPDATE`.
  Transfers lock account IDs in sorted order to reduce deadlock risk.
- A transaction and its balance changes are committed or rolled back together
  by the caller's database transaction.
- The audit trigger stores before/after row images as JSONB.

## Normalization

- **1NF:** Each field stores one atomic value; repeating transaction data is not
  embedded in customer rows.
- **2NF:** Each table uses a single-column primary key; non-key attributes depend
  on the whole key.
- **3NF:** Branch and account-type descriptions are stored in their own tables.
  Accounts reference those tables rather than repeating descriptive attributes.

## Important procedure usage

```sql
CALL post_account_transaction(
  1,
  'DEPOSIT',
  500.00,
  '11111111-1111-4111-8111-111111111111'::uuid
);
```

Use a new idempotency UUID for each new logical request. When retrying after a
timeout, reuse the same UUID. The unique constraint prevents a second ledger row.
The caller should commit or roll back the surrounding transaction.

## Query optimization

Run `sql/12_performance_analysis.sql` and record the actual plan from your
environment in `docs/performance_results.md`. Execution plans depend on hardware,
PostgreSQL configuration, data distribution, and cache state; this repository
does not invent benchmark timings.

## GitHub submission

Create a new GitHub repository named `banking-transaction-database`, then from
this project folder:

```bash
git init
git add .
git commit -m "Add PostgreSQL banking transaction database"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/banking-transaction-database.git
git push -u origin main
```

Replace `YOUR_USERNAME` with your GitHub username.

## Limitations / production notes

This is an educational database assignment, not a production banking platform.
For production, add role-based privileges, encrypted backups, stronger KYC and
regulatory controls, immutable external audit retention, reconciliation,
currency/fee rules, reversal workflows, and operational monitoring. A production
system should also define how idempotency conflicts are returned to clients and
should test concurrency under the selected isolation level.
