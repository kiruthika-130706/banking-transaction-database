-- 1. JOIN: customer accounts and branch details.
SELECT * FROM v_customer_account_details ORDER BY customer_id LIMIT 25;

-- 2. Subquery: customers whose combined balance exceeds the average customer balance.
SELECT c.customer_id,c.first_name,c.last_name
FROM customers c
WHERE (SELECT COALESCE(SUM(a.balance),0)
       FROM accounts a WHERE a.customer_id = c.customer_id)
      > (SELECT AVG(total_balance)
         FROM (SELECT SUM(balance) AS total_balance
               FROM accounts GROUP BY customer_id) x);

-- 3. CTE: top 10 customers by total account balance.
WITH customer_totals AS (
  SELECT c.customer_id,c.first_name,c.last_name,SUM(a.balance) AS total_balance
  FROM customers c JOIN accounts a USING(customer_id)
  GROUP BY c.customer_id,c.first_name,c.last_name
)
SELECT * FROM customer_totals ORDER BY total_balance DESC LIMIT 10;

-- 4. Window function: rank transactions within each account by amount.
SELECT account_id,transaction_id,amount,
       RANK() OVER (PARTITION BY account_id ORDER BY amount DESC) AS amount_rank
FROM transactions;

-- 5. Running total per account.
SELECT account_id,created_at,amount,
       SUM(amount) OVER (
         PARTITION BY account_id ORDER BY created_at,transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_transaction_amount
FROM transactions;

-- 6. Monthly transaction report.
SELECT * FROM v_monthly_transaction_summary ORDER BY month,transaction_type;

-- 7. Accounts with no successful transactions.
SELECT a.account_id,a.account_number
FROM accounts a
WHERE NOT EXISTS (
  SELECT 1 FROM transactions t
  WHERE t.account_id = a.account_id AND t.status = 'SUCCESS'
);

-- 8. Audit history for account records.
SELECT * FROM audit_logs WHERE table_name = 'accounts'
ORDER BY changed_at DESC LIMIT 50;
