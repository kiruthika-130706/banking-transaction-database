CREATE OR REPLACE FUNCTION audit_row_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_old JSONB;
  v_new JSONB;
  v_key TEXT;
BEGIN
  IF TG_OP IN ('UPDATE','DELETE') THEN v_old := to_jsonb(OLD); END IF;
  IF TG_OP IN ('INSERT','UPDATE') THEN v_new := to_jsonb(NEW); END IF;

  v_key := COALESCE(v_new ->> TG_ARGV[0], v_old ->> TG_ARGV[0]);

  INSERT INTO audit_logs(table_name,operation,record_key,old_data,new_data)
  VALUES (TG_TABLE_NAME,TG_OP,v_key,v_old,v_new);

  IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_accounts_audit ON accounts;
CREATE TRIGGER trg_accounts_audit
AFTER INSERT OR UPDATE OR DELETE ON accounts
FOR EACH ROW EXECUTE FUNCTION audit_row_change('account_id');

DROP TRIGGER IF EXISTS trg_transactions_audit ON transactions;
CREATE TRIGGER trg_transactions_audit
AFTER INSERT OR UPDATE OR DELETE ON transactions
FOR EACH ROW EXECUTE FUNCTION audit_row_change('transaction_id');
