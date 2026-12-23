-- Capture baseline and indexed plans. Run after loading sample data.
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id,amount,created_at
FROM transactions
WHERE account_id = 25
ORDER BY created_at DESC
LIMIT 20;

EXPLAIN (ANALYZE, BUFFERS)
SELECT status,COUNT(*),SUM(amount)
FROM transactions
WHERE created_at >= CURRENT_DATE - INTERVAL '90 days'
GROUP BY status;

-- Refresh planner statistics after bulk load.
ANALYZE customers;
ANALYZE accounts;
ANALYZE transactions;

-- Inspect index usage and table size.
SELECT relname,indexrelname,idx_scan,idx_tup_read,idx_tup_fetch
FROM pg_stat_user_indexes
ORDER BY idx_scan DESC;

SELECT relname,n_live_tup,n_dead_tup
FROM pg_stat_user_tables
ORDER BY n_live_tup DESC;

-- Record actual execution time, planning time, buffers, and scan type
-- from your own PostgreSQL instance in docs/performance_results.md.
