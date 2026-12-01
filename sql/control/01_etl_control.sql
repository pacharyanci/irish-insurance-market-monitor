-- The control table: one row per transformation step (filled from the files in sql/transform/)
CREATE TABLE IF NOT EXISTS etl_control (
    query_id          INT AUTO_INCREMENT PRIMARY KEY,
    step_order        INT           NOT NULL,             -- run order (from the file header)
    query_name        VARCHAR(100)  NOT NULL,             -- file name without .sql, e.g. 030_dim_insurer
    layer             VARCHAR(20)   NOT NULL,             -- dimension / fact / mart
    target_table      VARCHAR(64)   NOT NULL,             -- table the step builds
    primary_key       VARCHAR(300),                       -- columns of the table's primary key
    description       VARCHAR(500),
    sql_file          VARCHAR(200)  NOT NULL,             -- e.g. sql/transform/030_dim_insurer.sql
    sql_text          MEDIUMTEXT    NOT NULL,             -- the SELECT that builds the table
    sql_hash          CHAR(64)      NOT NULL,             -- fingerprint: changes when the file changes
    is_active         TINYINT(1)    NOT NULL DEFAULT 1,   -- 0 = file removed, step skipped
    last_run_id       VARCHAR(30),
    last_run_at       DATETIME,
    last_status       VARCHAR(10),                        -- OK / FAILED
    last_duration_sec DECIMAL(10,1),
    last_rows         INT,
    last_error        VARCHAR(2000),
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_query_name (query_name),
    INDEX ix_step_order (step_order)
) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
