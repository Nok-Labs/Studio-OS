-- +goose Up
-- +goose StatementBegin

ALTER TABLE projects
  ADD COLUMN last_activity_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  ADD COLUMN archived_at TIMESTAMPTZ,
  ALTER COLUMN status SET DEFAULT 'active';

-- The generic set_updated_at() fires on every UPDATE of projects. An activity
-- touch must not rewrite updated_at, so give projects its own trigger that only
-- fires when a project-owned field actually changes. Install it before the
-- backfill so the backfill does not rewrite every project's updated_at.
CREATE OR REPLACE FUNCTION set_project_updated_at() RETURNS TRIGGER AS $$
BEGIN
  IF (NEW.name, NEW.summary, NEW.status, NEW.metadata, NEW.deleted_at)
     IS DISTINCT FROM
     (OLD.name, OLD.summary, OLD.status, OLD.metadata, OLD.deleted_at) THEN
    NEW.updated_at = now();
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS projects_updated_at ON projects;
CREATE TRIGGER projects_updated_at
  BEFORE UPDATE ON projects
  FOR EACH ROW EXECUTE FUNCTION set_project_updated_at();

-- Existing projects get a sensible activity clock. Tasks carry the real work,
-- so the newest task change wins when there is one.
UPDATE projects p
SET last_activity_at = COALESCE(
  (SELECT MAX(t.updated_at) FROM tasks t WHERE t.project_id = p.id),
  p.updated_at
);

-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin

DROP TRIGGER IF EXISTS projects_updated_at ON projects;
CREATE TRIGGER projects_updated_at
  BEFORE UPDATE ON projects
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE projects
  DROP COLUMN archived_at,
  DROP COLUMN last_activity_at,
  ALTER COLUMN status SET DEFAULT 'draft';

DROP FUNCTION IF EXISTS set_project_updated_at();

-- +goose StatementEnd
