<?php
require_once __DIR__ . '/db_config.php';

// PHP 8.1+ makes mysqli throw exceptions by default. This project uses
// explicit return-value / connect_errno checks instead, so restore the
// silent mode those checks rely on. (Hosting runs PHP 8.4.)
mysqli_report(MYSQLI_REPORT_OFF);

function aqua_db() {
    static $mysqli = null;
    if ($mysqli === null) {
        $mysqli = @new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME, DB_PORT);
        if ($mysqli->connect_errno) {
            http_response_code(500);
            exit('db connect failed');
        }
        $mysqli->set_charset('utf8mb4');
    }
    return $mysqli;
}

function aqua_ensure_table() {
    aqua_db()->query(
        "CREATE TABLE IF NOT EXISTS AquaData (
            id TINYINT UNSIGNED NOT NULL PRIMARY KEY DEFAULT 1,
            table_timestamp INT UNSIGNED NOT NULL,
            pump_status TINYINT NOT NULL
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
    );
}

function aqua_require_key() {
    if (isset($_GET['key'])) {
        $key = $_GET['key'];
    } elseif (isset($_POST['key'])) {
        $key = $_POST['key'];
    } else {
        $key = '';
    }
    if (!hash_equals(API_KEY, (string)$key)) {
        http_response_code(403);
        exit('forbidden');
    }
}
