<?php
require_once __DIR__ . '/db.php';

aqua_require_key();
aqua_ensure_table();
aqua_db()->query(
    "REPLACE INTO AquaData (id, table_timestamp, pump_status) VALUES (1, UNIX_TIMESTAMP(), 1)"
);
echo 'ok';
