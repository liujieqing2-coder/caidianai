-- ============================================================
-- 创维彩电"智领未来"全场景AI应用大赛 - SQLite 版建表脚本
-- ============================================================

PRAGMA foreign_keys = ON;
PRAGMA encoding = 'UTF-8';

-- 1. 报名主表
DROP TABLE IF EXISTS registrations;
CREATE TABLE registrations (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    project_name    TEXT    NOT NULL,
    category        TEXT    NOT NULL CHECK(category IN ('产品研发','营销服务','运营管理','技术创新','用户体验')),
    leader_name     TEXT    NOT NULL,
    leader_dept     TEXT    NOT NULL,
    pain_point      TEXT    NOT NULL CHECK(length(pain_point) <= 500),
    status          INTEGER NOT NULL DEFAULT 0 CHECK(status IN (0,1,2,3)),
    submit_time     TEXT    NOT NULL DEFAULT (datetime('now','localtime')),
    review_time     TEXT    NULL,
    reviewer        TEXT    NULL,
    review_remark   TEXT    NULL,
    created_at      TEXT    NOT NULL DEFAULT (datetime('now','localtime')),
    updated_at      TEXT    NOT NULL DEFAULT (datetime('now','localtime'))
);

CREATE INDEX idx_reg_category     ON registrations(category);
CREATE INDEX idx_reg_status       ON registrations(status);
CREATE INDEX idx_reg_submit_time  ON registrations(submit_time);
CREATE INDEX idx_reg_leader_dept  ON registrations(leader_dept);

-- 2. 组员表
DROP TABLE IF EXISTS team_members;
CREATE TABLE team_members (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    registration_id  INTEGER NOT NULL,
    member_name      TEXT    NOT NULL,
    member_dept      TEXT    NOT NULL,
    sort_order       INTEGER NOT NULL DEFAULT 0,
    created_at       TEXT    NOT NULL DEFAULT (datetime('now','localtime')),
    FOREIGN KEY (registration_id) REFERENCES registrations(id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX idx_tm_registration_id ON team_members(registration_id);

-- 3. 评比类型字典表
DROP TABLE IF EXISTS categories;
CREATE TABLE categories (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    name       TEXT    NOT NULL UNIQUE,
    sort_order INTEGER NOT NULL DEFAULT 0,
    is_active  INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0,1))
);

INSERT INTO categories (name, sort_order) VALUES
    ('产品研发', 1),
    ('营销服务', 2),
    ('运营管理', 3),
    ('技术创新', 4),
    ('用户体验', 5);

-- 4. 状态变更日志表
DROP TABLE IF EXISTS status_logs;
CREATE TABLE status_logs (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    registration_id  INTEGER NOT NULL,
    old_status       INTEGER NULL,
    new_status       INTEGER NOT NULL,
    operator         TEXT    NOT NULL,
    remark           TEXT    NULL,
    created_at       TEXT    NOT NULL DEFAULT (datetime('now','localtime')),
    FOREIGN KEY (registration_id) REFERENCES registrations(id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX idx_sl_registration_id ON status_logs(registration_id);
