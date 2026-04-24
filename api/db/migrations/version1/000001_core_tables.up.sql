CREATE OR REPLACE FUNCTION set_updated_at()
    RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS users (
    id         uuid         PRIMARY KEY DEFAULT gen_random_uuid(),
    name       varchar(255) NOT NULL,
    email      varchar(255) NOT NULL UNIQUE,
    created_at timestamptz  NOT NULL DEFAULT now(),
    updated_at timestamptz  NOT NULL DEFAULT now()
);

CREATE TRIGGER users_set_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION set_updated_at();

-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS user_account (
    id                   uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id             uuid        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    third_party_platform varchar(50) NOT NULL DEFAULT 'github.com',
    oauth_token_enc      text        NOT NULL,
    oauth_refresh_token  text,
    token_expires_at     timestamptz,
    created_at           timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_user_account_owner_id ON user_account(owner_id);

-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS repositories (
    id         uuid         PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    uuid         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    github_id  bigint       NOT NULL,
    full_name  varchar(255) NOT NULL,
    url        text         NOT NULL,
    synced_at  timestamptz,
    created_at timestamptz  NOT NULL DEFAULT now(),

    CONSTRAINT uq_repositories_user_github UNIQUE (user_id, github_id)
);

CREATE INDEX idx_repositories_user_id ON repositories(user_id);

-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS commits (
    id           uuid         PRIMARY KEY DEFAULT gen_random_uuid(),
    repo_id      uuid         NOT NULL REFERENCES repositories(id) ON DELETE CASCADE,
    sha          varchar(40)  NOT NULL,
    message      text         NOT NULL,
    author_name  varchar(255) NOT NULL,
    committed_at timestamptz  NOT NULL,
    url          text         NOT NULL,

    CONSTRAINT uq_commits_repo_sha UNIQUE (repo_id, sha)
);

CREATE INDEX idx_commits_repo_id      ON commits(repo_id);
CREATE INDEX idx_commits_committed_at ON commits(committed_at);

-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS pull_requests (
    id               uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
    repo_id          uuid        NOT NULL REFERENCES repositories(id) ON DELETE CASCADE,
    github_pr_number integer     NOT NULL,
    title            text        NOT NULL,
    state            varchar(10) NOT NULL CHECK (state IN ('open', 'closed', 'merged')),
    opened_at        timestamptz NOT NULL,
    merged_at        timestamptz,
    url              text        NOT NULL,

    CONSTRAINT uq_pull_requests_repo_pr UNIQUE (repo_id, github_pr_number)
);

CREATE INDEX idx_pull_requests_repo_id ON pull_requests(repo_id);
CREATE INDEX idx_pull_requests_state   ON pull_requests(state);

-- ─────────────────────────────────────────────────────────────────────────────

CREATE TYPE work_entry_type AS ENUM ('feature', 'bug', 'review', 'refactor', 'chore');

CREATE TABLE IF NOT EXISTS work_entries (
    id                uuid            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id           uuid            NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title             varchar(255)    NOT NULL,
    description       text,
    type              work_entry_type NOT NULL,
    minutes_spent     integer         NOT NULL CHECK (minutes_spent > 0),
    date              date            NOT NULL,
    linked_pr_id      uuid            REFERENCES pull_requests(id) ON DELETE SET NULL,
    linked_commit_sha varchar(40),
    created_at        timestamptz     NOT NULL DEFAULT now(),
    updated_at        timestamptz     NOT NULL DEFAULT now()
);

CREATE TRIGGER work_entries_set_updated_at
    BEFORE UPDATE ON work_entries
    FOR EACH ROW
    EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_work_entries_user_id ON work_entries(user_id);
CREATE INDEX idx_work_entries_date    ON work_entries(date);
CREATE INDEX idx_work_entries_type    ON work_entries(type);
