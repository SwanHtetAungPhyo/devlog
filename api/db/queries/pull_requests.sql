-- name: UpsertPullRequest :one
INSERT INTO pull_requests (repo_id, github_pr_number, title, state, opened_at, merged_at, url)
VALUES (@repo_id, @github_pr_number, @title, @state, @opened_at, @merged_at, @url)
ON CONFLICT (repo_id, github_pr_number) DO UPDATE
    SET title     = EXCLUDED.title,
        state     = EXCLUDED.state,
        merged_at = EXCLUDED.merged_at,
        url       = EXCLUDED.url
RETURNING *;

-- name: GetPullRequestByID :one
SELECT * FROM pull_requests
WHERE id = @id;

-- name: ListPullRequestsByRepo :many
SELECT * FROM pull_requests
WHERE repo_id = @repo_id
ORDER BY opened_at DESC
LIMIT @limit_count OFFSET @offset_count;

-- name: ListPullRequestsByRepoAndState :many
SELECT * FROM pull_requests
WHERE repo_id = @repo_id
  AND state = @state
ORDER BY opened_at DESC;

-- name: ListPullRequestsByDateRange :many
SELECT * FROM pull_requests
WHERE repo_id = @repo_id
  AND opened_at >= @date_from
  AND opened_at <= @date_to
ORDER BY opened_at DESC;

-- name: CountPullRequestsByState :many
SELECT state, COUNT(*) AS count
FROM pull_requests
WHERE repo_id = @repo_id
GROUP BY state;
