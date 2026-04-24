-- name: CreateUser :one
INSERT INTO users (name, email)
VALUES (@name, @email)
RETURNING *;

-- name: GetUserByID :one
SELECT * FROM users
WHERE id = @id;

-- name: GetUserByEmail :one
SELECT * FROM users
WHERE email = @email;

-- name: UpdateUser :one
UPDATE users
SET name = @name, updated_at = now()
WHERE id = @id
RETURNING *;

-- name: DeleteUser :exec
DELETE FROM users
WHERE id = @id;
