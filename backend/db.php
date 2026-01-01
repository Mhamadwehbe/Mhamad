<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}


$conn = new mysqli("fdb1033.awardspace.net", "4722039_cli", "71096407Ssm", "4722039_cli");
$conn->set_charset("utf8");
if ($conn->connect_error) die("DB Error");
