CREATE INDEX IF NOT EXISTS idx_accounts_customer ON accounts(customer_id);
CREATE INDEX IF NOT EXISTS idx_accounts_branch ON accounts(branch_id);
CREATE INDEX IF NOT EXISTS idx_transactions_account_date
    ON transactions(account_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_status_date
    ON transactions(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_related_account
    ON transactions(related_account_id) WHERE related_account_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_customers_status ON customers(status);
