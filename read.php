<?php
require_once __DIR__ . '/db.php';

header('Content-Type: application/json');
header('Cache-Control: no-store');

$db = aqua_db();

$tbl = $db->query("SHOW TABLES LIKE 'AquaData'");
if (!$tbl || $tbl->num_rows === 0) {
    echo json_encode(['exists' => false]);
    exit;
}

$res = $db->query("SELECT table_timestamp, pump_status FROM AquaData WHERE id = 1");
$row = $res ? $res->fetch_assoc() : null;
if (!$row) {
    echo json_encode(['exists' => true, 'has_row' => false]);
    exit;
}

echo json_encode([
    'exists'  => true,
    'has_row' => true,
    'ts'      => (int)$row['table_timestamp'],
    'status'  => (int)$row['pump_status'],
]);
