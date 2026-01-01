<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require "db.php";


error_reporting(0);
ini_set('display_errors', 0);


$appointment_id = isset($_POST['appointment_id'])
  ? (int)$_POST['appointment_id']
  : 0;

$patient_id = isset($_POST['patient_id'])
  ? (int)$_POST['patient_id']
  : 0;

if ($appointment_id <= 0 || $patient_id <= 0) {
  echo json_encode([
    "success" => false,
    "message" => "missing data"
  ]);
  exit;
}


$stmt = $conn->prepare("
  UPDATE appointments
  SET status = 'cancelled'
  WHERE id = ? AND patient_id = ? AND status = 'pending'
");

$stmt->bind_param("ii", $appointment_id, $patient_id);
$stmt->execute();

echo json_encode([
  "success" => $stmt->affected_rows > 0
]);
