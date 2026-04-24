-- name: CreateWorkEntry :one
INSERT INTO work_entries (user_id, title, description, type, minutes_spent, date, linked_pr_id, linked_commit_sha)
VALUES (@user_id, @title, @description, @type, @minutes_spent, @date, @linked_pr_id, @linked_commit_sha)
RETURNING *;

-- name: GetWorkEntryByID :one
SELECT * FROM work_entries
WHERE id = @id AND user_id = @user_id;

-- name: ListWorkEntriesByUser :many
SELECT * FROM work_entries
WHERE user_id = @user_id
ORDER BY date DESC, created_at DESC
LIMIT @limit_count OFFSET @offset_count;

-- name: ListWorkEntriesByDate :many
SELECT * FROM work_entries
WHERE user_id = @user_id
  AND date = @date
ORDER BY created_at DESC;

-- name: ListWorkEntriesByDateRange :many
SELECT * FROM work_entries
WHERE user_id = @user_id
  AND date >= @date_from
  AND date <= @date_to
ORDER BY date DESC, created_at DESC;

-- name: ListWorkEntriesByType :many
SELECT * FROM work_entries
WHERE user_id = @user_id
  AND type = @type
ORDER BY date DESC;

-- name: UpdateWorkEntry :one
UPDATE work_entries
SET title             = @title,
    description       = @description,
    type              = @type,
    minutes_spent     = @minutes_spent,
    date              = @date,
    linked_pr_id      = @linked_pr_id,
    linked_commit_sha = @linked_commit_sha,
    updated_at        = now()
WHERE id = @id AND user_id = @user_id
RETURNING *;

-- name: DeleteWorkEntry :exec
DELETE FROM work_entries
WHERE id = @id AND user_id = @user_id;

-- name: SumMinutesByDay :many
SELECT date, SUM(minutes_spent) AS total_minutes
FROM work_entries
WHERE user_id = @user_id
  AND date >= @date_from
  AND date <= @date_to
GROUP BY date
ORDER BY date;

-- name: SumMinutesByType :many
SELECT type, COUNT(*) AS entry_count, SUM(minutes_spent) AS total_minutes
FROM work_entries
WHERE user_id = @user_id
  AND date >= @date_from
  AND date <= @date_to
GROUP BY type
ORDER BY total_minutes DESC;
