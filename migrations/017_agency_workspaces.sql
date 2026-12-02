-- Additive agency collaboration model. Existing projects remain owned by the
-- same user and are attached to a private Solo workspace in init_db().
CREATE TABLE IF NOT EXISTS workspaces (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    kind TEXT NOT NULL CHECK(kind IN ('solo','agency')),
    created_by TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS workspace_members (
    workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    roles TEXT NOT NULL DEFAULT '[]',
    can_approve INTEGER NOT NULL DEFAULT 0 CHECK(can_approve IN (0,1)),
    status TEXT NOT NULL DEFAULT 'active' CHECK(status IN ('active','revoked')),
    joined_at TEXT NOT NULL,
    PRIMARY KEY(workspace_id,user_id)
);
CREATE INDEX IF NOT EXISTS workspace_members_user ON workspace_members(user_id,status);

CREATE TABLE IF NOT EXISTS workspace_projects (
    project_id TEXT PRIMARY KEY REFERENCES projects(id) ON DELETE CASCADE,
    workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
    created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS workspace_projects_workspace ON workspace_projects(workspace_id,project_id);

CREATE TABLE IF NOT EXISTS project_access (
    project_id TEXT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    granted_by TEXT REFERENCES users(id) ON DELETE SET NULL,
    granted_at TEXT NOT NULL,
    PRIMARY KEY(project_id,user_id)
);
CREATE INDEX IF NOT EXISTS project_access_user ON project_access(user_id,project_id);

CREATE TABLE IF NOT EXISTS workspace_invitations (
    id TEXT PRIMARY KEY,
    workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    token_hash TEXT NOT NULL UNIQUE,
    roles TEXT NOT NULL DEFAULT '[]',
    can_approve INTEGER NOT NULL DEFAULT 0 CHECK(can_approve IN (0,1)),
    project_ids TEXT NOT NULL DEFAULT '[]',
    invited_by TEXT REFERENCES users(id) ON DELETE SET NULL,
    expires_at TEXT NOT NULL,
    accepted_at TEXT,
    revoked_at TEXT,
    created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS workspace_invitations_email ON workspace_invitations(email,workspace_id);

CREATE TABLE IF NOT EXISTS workspace_audit_events (
    id TEXT PRIMARY KEY,
    workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
    actor_user_id TEXT REFERENCES users(id) ON DELETE SET NULL,
    project_id TEXT REFERENCES projects(id) ON DELETE SET NULL,
    event TEXT NOT NULL,
    details TEXT NOT NULL,
    created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS workspace_audit_events_workspace ON workspace_audit_events(workspace_id,created_at);

CREATE TABLE IF NOT EXISTS content_version_authors (
    version_id TEXT PRIMARY KEY REFERENCES content_versions(id) ON DELETE CASCADE,
    user_id TEXT REFERENCES users(id) ON DELETE SET NULL,
    created_at TEXT NOT NULL
);
INSERT OR IGNORE INTO content_version_authors(version_id,user_id,created_at)
SELECT cv.id,c.owner_id,cv.created_at
FROM content_versions cv
JOIN tasks t ON t.id=cv.task_id
JOIN plans pl ON pl.id=t.plan_id
JOIN briefs b ON b.id=pl.brief_id
JOIN conversations c ON c.id=b.conversation_id;
