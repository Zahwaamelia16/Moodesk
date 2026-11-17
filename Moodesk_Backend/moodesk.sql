
-- =========================================
-- MOODESK DATABASE
-- =========================================

-- 1. TABEL USERS
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. TABEL TASKS
CREATE TABLE tasks (
    task_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    title VARCHAR(150) NOT NULL,
    subject VARCHAR(100) NOT NULL,
    description TEXT,
    deadline TIMESTAMPTZ NOT NULL,
    is_important BOOLEAN NOT NULL DEFAULT FALSE,
    complexity VARCHAR(20) NOT NULL
        CHECK (complexity IN ('Rendah', 'Sedang', 'Tinggi')),
    energy_needed VARCHAR(20) NOT NULL
        CHECK (energy_needed IN ('Rendah', 'Sedang', 'Tinggi')),
    status VARCHAR(20) NOT NULL DEFAULT 'Belum Selesai'
        CHECK (status IN ('Belum Selesai', 'Selesai')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMPTZ,

    CONSTRAINT fk_tasks_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
);

CREATE INDEX idx_tasks_user ON tasks(user_id);
CREATE INDEX idx_tasks_deadline ON tasks(deadline);
CREATE INDEX idx_tasks_user_status ON tasks(user_id, status);

-- 3. TABEL MOOD CHECK INS
CREATE TABLE mood_check_ins (
    checkin_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    mood VARCHAR(30) NOT NULL
        CHECK (mood IN ('Semangat', 'Biasa Aja', 'Kesal')),
    energy_level VARCHAR(20) NOT NULL
        CHECK (energy_level IN ('Rendah', 'Sedang', 'Tinggi')),
    checkin_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_checkin_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
);

CREATE INDEX idx_checkin_user ON mood_check_ins(user_id);
CREATE INDEX idx_checkin_date ON mood_check_ins(checkin_at);

-- 4. TABEL USER SETTINGS
CREATE TABLE user_settings (
    setting_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL,
    reminder_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    reminder_before_minutes INTEGER NOT NULL DEFAULT 1440
        CHECK (reminder_before_minutes >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_settings_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
);

-- 5. TABEL TASK ACTIVITIES
CREATE TABLE task_activities (
    activity_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    task_id UUID NOT NULL,
    activity_type VARCHAR(30) NOT NULL
        CHECK (activity_type IN ('Created', 'Updated', 'Completed')),
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_activities_task
        FOREIGN KEY (task_id)
        REFERENCES tasks(task_id)
        ON DELETE CASCADE
);

CREATE INDEX idx_activities_task ON task_activities(task_id);

-- 6. TABEL USER DEVICES
CREATE TABLE user_devices (
    device_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    fcm_token TEXT UNIQUE NOT NULL,
    platform VARCHAR(20) NOT NULL
        CHECK (platform IN ('Android', 'iOS')),
    last_seen TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_devices_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
);

CREATE INDEX idx_devices_user ON user_devices(user_id);
