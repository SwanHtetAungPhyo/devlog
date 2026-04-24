DROP INDEX IF EXISTS idx_user_account_owner_id;

DROP TABLE IF EXISTS user_account;

DROP TRIGGER IF EXISTS users_set_updated_at ON users;
DROP TABLE IF EXISTS users;

DROP FUNCTION IF EXISTS set_updated_at();
