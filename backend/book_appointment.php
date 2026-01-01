<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

error_reporting(0);
ini_set('display_errors', 0);

require "db.php";

$data = $_POST;

if (
  !isset($data['patient_id']) ||
  !isset($data['date']) ||
  !isset($data['time'])
) {
  echo json_encode([
    "success" => false,
    "message" => "Missing data"
  ]);
  exit;
}

$patient_id = (int)$data['patient_id'];
$doctor_id  = 4;
$appt_date  = $data['date'];
$appt_time  = $data['time'];


date_default_timezone_set("Asia/Beirut");
$today   = date("Y-m-d");
$nowTime = date("H:i:s");

if ($appt_date < $today) {
  echo json_encode([
    "success" => false,
    "message" => "This day is no longer available"
  ]);
  exit;
}

if ($appt_date == $today && $appt_time <= $nowTime) {
  echo json_encode([
    "success" => false,
    "message" => "This time has already passed"
  ]);
  exit;
}


$check = $conn->prepare("
  SELECT id
  FROM appointments
  WHERE doctor_id = ?
    AND appt_date = ?
    AND appt_time = ?
    AND status IN ('pending','confirmed')
");
$check->bind_param("iss", $doctor_id, $appt_date, $appt_time);
$check->execute();
$check->store_result();

if ($check->num_rows > 0) {
  echo json_encode([
    "success" => false,
    "message" => "This slot is already booked"
  ]);
  exit;
}


$reuse = $conn->prepare("
  UPDATE appointments
  SET status = 'pending', patient_id = ?
  WHERE doctor_id = ?
    AND appt_date = ?
    AND appt_time = ?
    AND status = 'cancelled'
  LIMIT 1
");
$reuse->bind_param(
  "iiss",
  $patient_id,
  $doctor_id,
  $appt_date,
  $appt_time
);
$reuse->execute();

if ($reuse->affected_rows > 0) {
  echo json_encode([
    "success" => true
  ]);
  exit;
}

$stmt = $conn->prepare("
  INSERT INTO appointments
  (patient_id, doctor_id, appt_date, appt_time, status)
  VALUES (?, ?, ?, ?, 'pending')
");
$stmt->bind_param(
  "iiss",
  $patient_id,
  $doctor_id,
  $appt_date,
  $appt_time
);

echo json_encode([
  "success" => $stmt->execute()
]);
