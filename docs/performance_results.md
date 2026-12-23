# Performance Analysis Results

Fill this document with output from your PostgreSQL installation.

## Test environment

- PostgreSQL version:
- OS / CPU / RAM:
- Shared buffers:
- Dataset counts:

## Query tested

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id, amount, created_at
FROM transactions
WHERE account_id = 25
ORDER BY created_at DESC
LIMIT 20;
```

## Observations

Record:
- Planning Time
- Execution Time
- Scan type (Index Scan / Bitmap / Sequential Scan)
- Shared buffer hits and reads
- Whether the composite index `idx_transactions_account_date` was selected

Do not compare timings across machines without documenting the environment.
