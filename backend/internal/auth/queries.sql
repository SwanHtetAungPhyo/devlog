-- name: UpsertUser :one
INSERT INTO users (user_name, email)
VALUES (@user_name, @email)
ON CONFLICT (email) DO UPDATE
    SET user_name = EXCLUDED.user_name
RETURNING *;

-- name: UpsertUserAccount :one
INSERT INTO user_account (owner_id, avatar_url, oauth_token, oauth_refresh_token, token_expire_at, installation_id)
VALUES (@owner_id, @avatar_url, @oauth_token, @oauth_refresh_token, @token_expire_at, @installation_id)
ON CONFLICT (owner_id) DO UPDATE
    SET avatar_url          = EXCLUDED.avatar_url,
        oauth_token         = EXCLUDED.oauth_token,
        oauth_refresh_token = EXCLUDED.oauth_refresh_token,
        token_expire_at     = EXCLUDED.token_expire_at,
        installation_id     = COALESCE(EXCLUDED.installation_id, user_account.installation_id)
RETURNING *;

-- name: GetMe :one
SELECT * FROM users
WHERE id = @id;
