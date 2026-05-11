-- +goose Up
-- +goose StatementBegin
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
-- +goose StatementEnd

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_name varchar,
  email varchar NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS user_account (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  avatar_url varchar,
  third_party_platform varchar(50) NOT NULL DEFAULT 'github.com',
  installation_id bigint,
  oauth_token text NOT NULL,
  oauth_refresh_token TEXT,
  token_expire_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


CREATE  TABLE IF NOT EXISTS  repositories (
  id  UUID PRIMARY KEY  default  pg_catalog.gen_random_uuid(),
  user_id UUID NOT NULL  REFERENCES  users(id) ON DELETE  CASCADE ,
  github_id bigint NOT NULL ,
  full_name  VARCHAR NOT NULL ,
  url TEXT NOT NULL ,
  synced_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ  NOT NULL  DEFAULT  now(),
  CONSTRAINT uq_repositories_user_github UNIQUE (user_id, github_id)
);

CREATE INDEX IF NOT EXISTS idx_repositories_user_id ON repositories(user_id);


-- +goose Down
DROP TABLE IF EXISTS repositories;
DROP TABLE IF EXISTS user_account;
DROP TABLE IF EXISTS users;
DROP FUNCTION IF EXISTS set_updated_at();