CREATE OR REPLACE VIEW v_customer_account_details AS
SELECT c.customer_id, c.first_name, c.last_name, c.email,
       a.account_id, a.account_number, at.type_name AS account_type,
       a.balance, a.currency, a.status AS account_status,
       b.branch_name, b.city AS branch_city
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id
JOIN account_types at ON at.account_type_id = a.account_type_id
JOIN branches b ON b.branch_id = a.branch_id;

CREATE OR REPLACE VIEW v_monthly_transaction_summary AS
SELECT date_trunc('month', created_at)::date AS month,
       transaction_type, status,
       COUNT(*) AS transaction_count,
       SUM(amount) AS total_amount
FROM transactions
GROUP BY 1,2,3;

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_customer_balances AS
SELECT c.customer_id, c.first_name, c.last_name,
       COUNT(a.account_id) AS account_count,
       COALESCE(SUM(a.balance),0)::numeric(18,2) AS total_balance
FROM customers c
LEFT JOIN accounts a ON a.customer_id = c.customer_id
GROUP BY c.customer_id,c.first_name,c.last_name;

CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_customer_balances_customer
ON mv_customer_balances(customer_id);

-- Refresh after balance changes / when reporting freshness is required:
-- REFRESH MATERIALIZED VIEW CONCURRENTLY mv_customer_balances;
