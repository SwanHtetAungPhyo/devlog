-- name: UpsertCommit :one
INSERT INTO commits (repo_id, sha, message, author_name, committed_at, url)
VALUES (@repo_id, @sha, @message, @author_name, @committed_at, @url)
ON CONFLICT (repo_id, sha) DO UPDATE
    SET message      = EXCLUDED.message,
        author_name  = EXCLUDED.author_name,
        committed_at = EXCLUDED.committed_at,
        url          = EXCLUDED.url
RETURNING *;

-- name: ListCommitsByRepo :many
SELECT * FROM commits
WHERE repo_id = @repo_id
ORDER BY committed_at DESC
LIMIT @limit_count OFFSET @offset_count;

-- name: ListCommitsByRepoAndDateRange :many
SELECT * FROM commits
WHERE repo_id = @repo_id
  AND committed_at >= @date_from
  AND committed_at <= @date_to
ORDER BY committed_at DESC;

-- name: CountCommitsByDay :many
SELECT DATE(committed_at) AS day, COUNT(*) AS count
FROM commits
WHERE repo_id = @repo_id
  AND committed_at >= @date_from
  AND committed_at <= @date_to
GROUP BY day
ORDER BY day;

-- name: GetLatestCommitByRepo :one
SELECT * FROM commits
WHERE repo_id = @repo_id
ORDER BY committed_at DESC
LIMIT 1;
