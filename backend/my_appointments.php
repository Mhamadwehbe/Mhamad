<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require "db.php";

$patient_id = isset($_GET['patient_id']) ? (int)$_GET['patient_id'] : 0;

if ($patient_id <= 0) {
  echo json_encode([]);
  exit;
}

$res = $conn->query("
  SELECT id, appt_date, appt_time, status
  FROM appointments
  WHERE patient_id = $patient_id
  ORDER BY appt_date, appt_time
");

echo json_encode($res->fetch_all(MYSQLI_ASSOC));
