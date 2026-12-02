-- Project-scoped collaboration tools. Additive only; existing messages,
-- projects, tasks, and content versions remain untouched.
CREATE TABLE IF NOT EXISTS project_chat_messages (
    id TEXT PRIMARY KEY,
    project_id TEXT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id TEXT REFERENCES users(id) ON DELETE SET NULL,
    kind TEXT NOT NULL DEFAULT 'human' CHECK(kind IN ('human','agent')),
    reference_id TEXT REFERENCES plans(id) ON DELETE SET NULL,
    body TEXT NOT NULL CHECK(length(body) BETWEEN 1 AND 4000),
    created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS project_chat_messages_project
    ON project_chat_messages(project_id, created_at, id);

CREATE TABLE IF NOT EXISTS task_assignments (
    task_id TEXT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    assigned_by TEXT REFERENCES users(id) ON DELETE SET NULL,
    is_lead INTEGER NOT NULL DEFAULT 0 CHECK(is_lead IN (0,1)),
    created_at TEXT NOT NULL,
    PRIMARY KEY(task_id, user_id)
);
CREATE UNIQUE INDEX IF NOT EXISTS task_assignments_one_lead
    ON task_assignments(task_id) WHERE is_lead=1;
CREATE INDEX IF NOT EXISTS task_assignments_user
    ON task_assignments(user_id, task_id);
