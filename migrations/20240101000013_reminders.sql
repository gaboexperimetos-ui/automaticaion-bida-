-- Recordatorios locales: avisos con fecha y hora que el usuario programa.
--
-- `due_at` se guarda en UTC ISO-8601 (`YYYY-MM-DDTHH:MM:SSZ`): el cliente
-- convierte desde su hora local y el servidor puede compararlo con
-- `strftime('%Y-%m-%dT%H:%M:%SZ','now')` sin depender del huso del proceso.
-- `acked_at` marca que el cliente ya lo mostró; `done` que el usuario lo
-- resolvió.

CREATE TABLE IF NOT EXISTS reminders (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    title       TEXT    NOT NULL,
    body        TEXT    NOT NULL DEFAULT '',
    due_at      TEXT    NOT NULL,
    done        INTEGER NOT NULL DEFAULT 0 CHECK (done IN (0, 1)),
    acked_at    TEXT,
    created_at  TEXT    NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now')),
    updated_at  TEXT    NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now'))
);

CREATE INDEX IF NOT EXISTS idx_reminders_due
    ON reminders (done, due_at);
