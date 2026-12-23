-- Re-runnable only on a fresh database (or after truncating the demo tables).
INSERT INTO branches(branch_code, branch_name, city, ifsc_code) VALUES
('CHN001','Chennai Central','Chennai','BANK000CHN1'),
('BLR001','Bengaluru Main','Bengaluru','BANK000BLR1'),
('HYD001','Hyderabad Main','Hyderabad','BANK000HYD1'),
('MUM001','Mumbai Fort','Mumbai','BANK000MUM1')
ON CONFLICT (branch_code) DO NOTHING;

INSERT INTO account_types(type_name, minimum_balance) VALUES
('SAVINGS', 1000), ('CURRENT', 5000), ('SALARY', 0)
ON CONFLICT (type_name) DO NOTHING;

-- Generate exactly 1,000 customers with deterministic unique contact details.
INSERT INTO customers(first_name,last_name,email,phone,date_of_birth,address,city)
SELECT
  (ARRAY['Aarav','Diya','Ishaan','Ananya','Kabir','Meera','Arjun','Nila','Rohan','Tara'])
    [1 + (g % 10)],
  'Customer' || g,
  'customer' || g || '@example.test',
  '9' || LPAD(g::text, 9, '0'),
  DATE '1970-01-01' + ((g * 13) % 12000)::int,
  g || ', Sample Street',
  (ARRAY['Chennai','Bengaluru','Hyderabad','Mumbai'])[1 + (g % 4)]
FROM generate_series(1,1000) AS g
ON CONFLICT (email) DO NOTHING;

-- One account per customer.
INSERT INTO accounts(account_number,customer_id,branch_id,account_type_id,balance)
SELECT
  'AC' || LPAD(c.customer_id::text, 16, '0'),
  c.customer_id,
  1 + ((c.customer_id - 1) % 4),
  1 + ((c.customer_id - 1) % 3),
  10000 + ((c.customer_id * 37) % 90000)
FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM accounts a WHERE a.customer_id = c.customer_id);

-- 10,000 sample transaction ledger rows, distributed over the 1,000 accounts.
-- These are historical demo rows; account balances are seeded independently.
INSERT INTO transactions
(idempotency_key,account_id,transaction_type,amount,status,description,created_at)
SELECT
  md5('seed-' || g)::uuid,
  1 + ((g - 1) % 1000),
  CASE WHEN g % 2 = 0 THEN 'DEPOSIT' ELSE 'WITHDRAWAL' END,
  (100 + (g % 4900))::numeric(16,2),
  'SUCCESS',
  'Generated sample transaction ' || g,
  clock_timestamp() - (g || ' minutes')::interval
FROM generate_series(1,10000) AS g
ON CONFLICT (idempotency_key) DO NOTHING;

ANALYZE customers;
ANALYZE accounts;
ANALYZE transactions;
