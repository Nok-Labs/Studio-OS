-- ===================================
-- PROJECTS
-- ===================================

-- name: CreateProject :one
INSERT INTO projects (owner_id, name, summary)
VALUES ($1, $2, $3)
RETURNING *;

-- name: GetProjectByID :one
SELECT * FROM projects
WHERE id = $1;

-- name: ListProjectsForUser :many
-- Projects the user can touch: owned by them or shared with them as a member.
-- The LEFT JOIN keeps owner-only projects that have no member rows yet.
SELECT DISTINCT p.*
FROM projects p
LEFT JOIN project_members m ON m.project_id = p.id AND m.user_id = $1
WHERE p.deleted_at IS NULL
  AND p.archived_at IS NULL
  AND (p.owner_id = $1 OR m.user_id IS NOT NULL);

-- name: UpdateProject :one
-- Partial update: NULLs for a field leave it unchanged. Passing an empty JSON
-- object to metadata clears it; sqlc.narg cannot express an explicit NULL.
UPDATE projects SET
  name     = COALESCE(sqlc.narg('name'), name),
  summary  = COALESCE(sqlc.narg('summary'), summary),
  status   = COALESCE(sqlc.narg('status'), status),
  metadata = COALESCE(sqlc.narg('metadata'), metadata)
WHERE id = sqlc.arg('id')
  AND deleted_at IS NULL
RETURNING *;

-- name: ListArchivedProjectsForOwner :many
-- Owner-only. Archived projects are hidden from every live list.
SELECT p.*
FROM projects p
WHERE p.owner_id = $1
  AND p.deleted_at IS NULL
  AND p.archived_at IS NOT NULL
ORDER BY p.archived_at DESC;

-- name: ArchiveProject :one
UPDATE projects
SET archived_at = now()
WHERE id = $1
  AND owner_id = $2
  AND deleted_at IS NULL
  AND archived_at IS NULL
RETURNING *;

-- name: RestoreProject :one
UPDATE projects
SET archived_at = NULL
WHERE id = $1
  AND owner_id = $2
  AND deleted_at IS NULL
  AND archived_at IS NOT NULL
RETURNING *;

-- name: TouchProjectActivity :exec
-- Only last_activity_at changes; the column-aware trigger keeps updated_at
-- meaning "the project row itself was edited".
UPDATE projects
SET last_activity_at = now()
WHERE id = $1
  AND deleted_at IS NULL
  AND archived_at IS NULL;

-- name: SoftDeleteProject :exec
UPDATE projects
SET deleted_at = now()
WHERE id = $1;

-- ===================================
-- PROJECT MEMBERS
-- ===================================

-- name: AddProjectMember :one
INSERT INTO project_members (project_id, user_id)
VALUES ($1, $2)
RETURNING *;

-- name: GetProjectMember :one
SELECT * FROM project_members
WHERE project_id = $1
  AND user_id = $2;

-- name: ListProjectMembers :many
-- Membership rows with the person behind them. The owner has no membership
-- row; the service prepends them so the client sees one team list.
SELECT
  pm.id,
  pm.project_id,
  pm.user_id,
  pm.created_at,
  u.email,
  pr.first_name,
  pr.last_name,
  pr.username,
  pr.display_name,
  pr.avatar_url
FROM project_members pm
JOIN users u ON u.id = pm.user_id
LEFT JOIN profiles pr ON pr.user_id = pm.user_id
WHERE pm.project_id = $1
ORDER BY pm.created_at ASC;

-- name: GetUserWithProfile :one
-- Public identity of one user. Used for the owner (no member row) and for
-- the member returned by an add, so responses carry names, not just ids.
SELECT
  u.id,
  u.email,
  pr.first_name,
  pr.last_name,
  pr.username,
  pr.display_name,
  pr.avatar_url
FROM users u
LEFT JOIN profiles pr ON pr.user_id = u.id
WHERE u.id = $1;

-- name: RemoveProjectMember :exec
DELETE FROM project_members
WHERE project_id = $1
  AND user_id = $2;

-- name: UnassignTasksByMember :exec
-- Called in the same transaction as RemoveProjectMember. A bare member removal
-- leaves tasks pointing at a user who can no longer open the project, which
-- makes /v1/tasks/me show tiles that 404 on tap.
UPDATE tasks
SET assignee_id = NULL
WHERE project_id = $1
  AND assignee_id = $2;

-- ===================================
-- TASKS
-- ===================================

-- name: CreateTask :one
INSERT INTO tasks (project_id, title, description, area, tags, status, assignee_id, due_date)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
RETURNING *;

-- name: GetTaskByID :one
SELECT * FROM tasks
WHERE id = $1;

-- name: ListTasksByProject :many
SELECT * FROM tasks
WHERE project_id = $1;

-- name: ListTasksByAssignee :many
-- The login-time "my tasks" board: assigned to me, in projects still alive,
-- and only while I still participate. A removed member keeps their assignee_id
-- until the removal transaction clears it; this guard also hides rows that were
-- already stale before that cleanup existed.
SELECT t.*
FROM tasks t
JOIN projects p ON p.id = t.project_id
WHERE t.assignee_id = $1
  AND p.deleted_at IS NULL
  AND p.archived_at IS NULL
  AND (
    p.owner_id = $1
    OR EXISTS (
      SELECT 1 FROM project_members pm
      WHERE pm.project_id = p.id AND pm.user_id = $1
    )
  );

-- name: CountOpenTasksForProjects :many
-- Open-task counts for a set of projects in one round trip. Used by the
-- project list, which shows a count on every card instead of per-card queries.
SELECT project_id, COUNT(*)::bigint AS open_task_count
FROM tasks
WHERE status <> 'done'
  AND project_id = ANY(sqlc.arg('project_ids')::uuid[])
GROUP BY project_id;

-- name: CountProjectMembersForProjects :many
-- Team size for a set of projects in one round trip. The owner has no
-- membership row, so add one; the filter ignores any stray owner row.
SELECT
  p.id AS project_id,
  (COUNT(pm.id) FILTER (WHERE pm.user_id <> p.owner_id) + 1)::bigint AS member_count
FROM projects p
LEFT JOIN project_members pm ON pm.project_id = p.id
WHERE p.id = ANY(sqlc.arg('project_ids')::uuid[])
GROUP BY p.id, p.owner_id;

-- name: UpdateTask :one
-- Partial update: NULLs for a field leave it unchanged.
UPDATE tasks SET
  title       = COALESCE(sqlc.narg('title'), title),
  description = COALESCE(sqlc.narg('description'), description),
  area        = COALESCE(sqlc.narg('area'), area),
  tags        = COALESCE(sqlc.narg('tags'), tags)
WHERE id = sqlc.arg('id')
RETURNING *;

-- name: UpdateTaskStatus :one
UPDATE tasks
SET status = $1
WHERE id = $2
RETURNING *;

-- name: SetTaskAssignee :one
-- Pass NULL to unassign.
UPDATE tasks
SET assignee_id = $1
WHERE id = $2
RETURNING *;

-- name: SetTaskDueDate :one
-- Pass NULL to clear.
UPDATE tasks
SET due_date = $1
WHERE id = $2
RETURNING *;

-- name: DeleteTask :exec
DELETE FROM tasks
WHERE id = $1;
