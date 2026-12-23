-- Connect to banking_db before running this file.
CREATE TABLE IF NOT EXISTS branches (
    branch_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    branch_code     VARCHAR(12) NOT NULL UNIQUE,
    branch_name     VARCHAR(100) NOT NULL,
    city            VARCHAR(80) NOT NULL,
    ifsc_code       VARCHAR(11) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS account_types (
    account_type_id SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_name       VARCHAR(30) NOT NULL UNIQUE,
    minimum_balance NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK (minimum_balance >= 0)
);

CREATE TABLE IF NOT EXISTS customers (
    customer_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name      VARCHAR(60) NOT NULL,
    last_name       VARCHAR(60) NOT NULL,
    email           VARCHAR(255) NOT NULL UNIQUE,
    phone           VARCHAR(20) NOT NULL UNIQUE,
    date_of_birth   DATE NOT NULL CHECK (date_of_birth < CURRENT_DATE),
    address         TEXT NOT NULL,
    city            VARCHAR(80) NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    status          VARCHAR(12) NOT NULL DEFAULT 'ACTIVE'
                    CHECK (status IN ('ACTIVE','INACTIVE','BLOCKED'))
);

CREATE TABLE IF NOT EXISTS accounts (
    account_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_number  VARCHAR(20) NOT NULL UNIQUE,
    customer_id     BIGINT NOT NULL REFERENCES customers(customer_id),
    branch_id       BIGINT NOT NULL REFERENCES branches(branch_id),
    account_type_id SMALLINT NOT NULL REFERENCES account_types(account_type_id),
    balance         NUMERIC(16,2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
    currency        CHAR(3) NOT NULL DEFAULT 'INR',
    status          VARCHAR(12) NOT NULL DEFAULT 'ACTIVE'
                    CHECK (status IN ('ACTIVE','FROZEN','CLOSED')),
    opened_at       TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE IF NOT EXISTS transactions (
    transaction_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reference_no        UUID NOT NULL UNIQUE DEFAULT gen_random_uuid(),
    idempotency_key     UUID NOT NULL UNIQUE,
    account_id          BIGINT NOT NULL REFERENCES accounts(account_id),
    related_account_id  BIGINT REFERENCES accounts(account_id),
    transaction_type    VARCHAR(12) NOT NULL
                        CHECK (transaction_type IN ('DEPOSIT','WITHDRAWAL','TRANSFER')),
    amount              NUMERIC(16,2) NOT NULL CHECK (amount > 0),
    status              VARCHAR(12) NOT NULL DEFAULT 'SUCCESS'
                        CHECK (status IN ('PENDING','SUCCESS','FAILED','REVERSED')),
    description         VARCHAR(255),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    CHECK (
      (transaction_type = 'TRANSFER' AND related_account_id IS NOT NULL
       AND related_account_id <> account_id)
      OR
      (transaction_type IN ('DEPOSIT','WITHDRAWAL') AND related_account_id IS NULL)
    )
);

CREATE TABLE IF NOT EXISTS audit_logs (
    audit_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name      TEXT NOT NULL,
    operation       VARCHAR(10) NOT NULL,
    record_key      TEXT,
    old_data        JSONB,
    new_data        JSONB,
    changed_at      TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    changed_by      TEXT NOT NULL DEFAULT CURRENT_USER
);
