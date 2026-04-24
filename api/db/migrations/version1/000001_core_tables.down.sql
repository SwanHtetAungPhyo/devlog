DROP INDEX IF EXISTS idx_work_entries_type;
DROP INDEX IF EXISTS idx_work_entries_date;
DROP INDEX IF EXISTS idx_work_entries_user_id;
DROP TRIGGER IF EXISTS work_entries_set_updated_at ON work_entries;
DROP TABLE IF EXISTS work_entries;
DROP TYPE  IF EXISTS work_entry_type;

DROP INDEX IF EXISTS idx_pull_requests_state;
DROP INDEX IF EXISTS idx_pull_requests_repo_id;
DROP TABLE IF EXISTS pull_requests;

DROP INDEX IF EXISTS idx_commits_committed_at;
DROP INDEX IF EXISTS idx_commits_repo_id;
DROP TABLE IF EXISTS commits;

DROP INDEX IF EXISTS idx_repositories_user_id;
DROP TABLE IF EXISTS repositories;

DROP INDEX IF EXISTS idx_user_account_owner_id;
DROP TABLE IF EXISTS user_account;

DROP TRIGGER IF EXISTS users_set_updated_at ON users;
DROP TABLE IF EXISTS users;

DROP FUNCTION IF EXISTS set_updated_at();
