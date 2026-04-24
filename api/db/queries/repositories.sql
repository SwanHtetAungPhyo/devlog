-- name: CreateRepository :one
INSERT INTO repositories (user_id, github_id, full_name, url)
VALUES (@user_id, @github_id, @full_name, @url)
RETURNING *;

-- name: GetRepositoryByID :one
SELECT * FROM repositories
WHERE id = @id AND user_id = @user_id;

-- name: ListRepositoriesByUserID :many
SELECT * FROM repositories
WHERE user_id = @user_id
ORDER BY created_at DESC;

-- name: UpdateRepositorySyncedAt :one
UPDATE repositories
SET synced_at = now()
WHERE id = @id AND user_id = @user_id
RETURNING *;

-- name: DeleteRepository :exec
DELETE FROM repositories
WHERE id = @id AND user_id = @user_id;
