-- HealthFinder schema starts empty; each module adds its own numbered file.
-- This first migration only records that the database was initialised.
CREATE TABLE IF NOT EXISTS app_meta (
    meta_key   VARCHAR(64) PRIMARY KEY,
    meta_value VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO app_meta (meta_key, meta_value) VALUES ('schema_owner', 'healthfinder')
    ON DUPLICATE KEY UPDATE meta_value = VALUES(meta_value);
