-- History: one row per step per run (etl_control only keeps the last run)
CREATE TABLE IF NOT EXISTS etl_run_log (
    run_log_id     INT AUTO_INCREMENT PRIMARY KEY,
    run_id         VARCHAR(30)   NOT NULL,      -- pipeline run (e.g. 2026-10-13_0130) or 'manual'
    query_name     VARCHAR(100)  NOT NULL,
    target_table   VARCHAR(64)   NOT NULL,
    started_at     DATETIME      NOT NULL,
    finished_at    DATETIME      NOT NULL,
    seconds        DECIMAL(10,1),
    status         VARCHAR(10)   NOT NULL,      -- OK / FAILED
    rows_built     INT,
    error_message  VARCHAR(2000),
    INDEX ix_run (run_id),
    INDEX ix_query (query_name)
) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
