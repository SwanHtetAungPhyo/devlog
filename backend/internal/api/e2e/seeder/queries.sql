-- name: CreateProject :one
INSERT INTO projects (name)
VALUES ($1)
RETURNING *;

-- name: DeleteProjectByID :exec
DELETE FROM projects WHERE id = $1;
