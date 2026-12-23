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
ANALYZE customers;
ANALYZE accounts;
ANALYZE transactions;
SELECT relname,indexrelname,idx_scan,idx_tup_read,idx_tup_fetch
FROM pg_stat_user_indexes
ORDER BY idx_scan DESC;

SELECT relname,n_live_tup,n_dead_tup
FROM pg_stat_user_tables
ORDER BY n_live_tup DESC;
