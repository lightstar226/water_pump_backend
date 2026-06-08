<?php
// Copy this file to db_config.php on the server and fill in real values.
// db_config.php must NOT be uploaded to source control.

define('DB_HOST', 'localhost');
define('DB_PORT', 3306);
define('DB_NAME', '');
define('DB_USER', '');
define('DB_PASS', '');

// Shared secret required by s1.php and s0.php (?key=...).
// Must match the value programmed into the ESP32 firmware.
define('API_KEY', '');
