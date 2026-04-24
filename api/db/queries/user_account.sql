-- name: CreateUserAccount :one
INSERT INTO user_account (owner_id, third_party_platform, oauth_token_enc, oauth_refresh_token, token_expires_at)
VALUES (@owner_id, @third_party_platform, @oauth_token_enc, @oauth_refresh_token, @token_expires_at)
RETURNING *;

-- name: GetUserAccountByOwnerID :one
SELECT * FROM user_account
WHERE owner_id = @owner_id;

-- name: UpdateUserAccountToken :one
UPDATE user_account
SET oauth_token_enc = @oauth_token_enc,
    oauth_refresh_token = @oauth_refresh_token,
    token_expires_at = @token_expires_at
WHERE owner_id = @owner_id
RETURNING *;

-- name: DeleteUserAccount :exec
DELETE FROM user_account
WHERE owner_id = @owner_id;
