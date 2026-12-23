-- All money movement and its ledger insert occur in one database transaction.
-- Call with a fresh UUID per logical request; retry with the SAME UUID on timeout.
CREATE OR REPLACE PROCEDURE post_account_transaction(
    IN p_account_id BIGINT,
    IN p_type VARCHAR,
    IN p_amount NUMERIC,
    IN p_idempotency_key UUID,
    IN p_related_account_id BIGINT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
  v_balance NUMERIC(16,2);
  v_existing BIGINT;
BEGIN
  IF p_amount IS NULL OR p_amount <= 0 THEN
    RAISE EXCEPTION 'Amount must be greater than zero';
  END IF;
  IF p_type NOT IN ('DEPOSIT','WITHDRAWAL','TRANSFER') THEN
    RAISE EXCEPTION 'Unsupported transaction type: %', p_type;
  END IF;

  -- Fast idempotency check. Unique constraint remains authoritative under races.
  SELECT transaction_id INTO v_existing
  FROM transactions WHERE idempotency_key = p_idempotency_key;
  IF FOUND THEN
    RAISE NOTICE 'Duplicate request ignored; existing transaction id %', v_existing;
    RETURN;
  END IF;

  IF p_type = 'TRANSFER' THEN
    IF p_related_account_id IS NULL OR p_related_account_id = p_account_id THEN
      RAISE EXCEPTION 'Transfer requires two different accounts';
    END IF;

    -- Lock in stable ID order to reduce deadlock risk for opposite-direction transfers.
    PERFORM 1 FROM accounts
    WHERE account_id IN (p_account_id, p_related_account_id)
    ORDER BY account_id
    FOR UPDATE;

    IF (SELECT count(*) FROM accounts
        WHERE account_id IN (p_account_id, p_related_account_id)
          AND status = 'ACTIVE') <> 2 THEN
      RAISE EXCEPTION 'Both accounts must exist and be active';
    END IF;

    SELECT balance INTO v_balance FROM accounts WHERE account_id = p_account_id;
    IF v_balance < p_amount THEN
      RAISE EXCEPTION 'Insufficient funds in account %', p_account_id;
    END IF;

    UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_account_id;
    UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_related_account_id;

  ELSIF p_type = 'WITHDRAWAL' THEN
    SELECT balance INTO v_balance FROM accounts
    WHERE account_id = p_account_id AND status = 'ACTIVE'
    FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Active source account not found'; END IF;
    IF v_balance < p_amount THEN RAISE EXCEPTION 'Insufficient funds'; END IF;
    UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_account_id;

  ELSE
    PERFORM 1 FROM accounts
    WHERE account_id = p_account_id AND status = 'ACTIVE'
    FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Active account not found'; END IF;
    UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_account_id;
  END IF;

  INSERT INTO transactions(
    idempotency_key, account_id, related_account_id,
    transaction_type, amount, status, description
  ) VALUES (
    p_idempotency_key, p_account_id,
    CASE WHEN p_type = 'TRANSFER' THEN p_related_account_id ELSE NULL END,
    p_type, p_amount, 'SUCCESS', 'Posted through post_account_transaction'
  );
EXCEPTION
  WHEN unique_violation THEN
    -- A concurrent retry may win the idempotency-key race. The exception
    -- rolls back this procedure's statement effects; caller can inspect the key.
    RAISE NOTICE 'Duplicate idempotency key; no second transaction created';
END;
$$;
