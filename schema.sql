-- AquaData: a single-row table holding the latest pump status reported by the ESP32.
-- s1.php and s0.php also create this table on demand, so running this DDL by hand is optional.

CREATE TABLE IF NOT EXISTS AquaData (
    id TINYINT UNSIGNED NOT NULL PRIMARY KEY DEFAULT 1,
    table_timestamp INT UNSIGNED NOT NULL,
    pump_status TINYINT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
