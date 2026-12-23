CREATE OR REPLACE FUNCTION get_account_balance(p_account_id BIGINT)
RETURNS NUMERIC(16,2)
LANGUAGE plpgsql
STABLE
AS $$
DECLARE v_balance NUMERIC(16,2);
BEGIN
  SELECT balance INTO v_balance
  FROM accounts
  WHERE account_id = p_account_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Account % does not exist', p_account_id;
  END IF;
  RETURN v_balance;
END;
$$;

CREATE OR REPLACE FUNCTION customer_account_summary(p_customer_id BIGINT)
RETURNS TABLE(account_id BIGINT, account_number VARCHAR, balance NUMERIC, account_status VARCHAR)
LANGUAGE sql
STABLE
AS $$
  SELECT a.account_id, a.account_number, a.balance, a.status
  FROM accounts a
  WHERE a.customer_id = p_customer_id
  ORDER BY a.account_id;
$$;
