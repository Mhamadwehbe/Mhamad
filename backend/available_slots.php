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

if (!isset($_GET['date'])) {
  echo json_encode([]);
  exit;
}

$date = $_GET['date'];
$doctor_id = 4;


date_default_timezone_set("Asia/Beirut");
$today   = date("Y-m-d");
$nowTime = date("H:i:s");


$day = date('N', strtotime($date));


$s = $conn->query("
  SELECT *
  FROM doctor_schedule
  WHERE doctor_id = $doctor_id
    AND day_of_week = $day
")->fetch_assoc();

if (!$s) {
  echo json_encode([]);
  exit;
}

$start = strtotime($date . " " . $s['start_time']);
$end   = strtotime($date . " " . $s['end_time']);
$step  = (int)$s['slot_minutes'] * 60;


$res = $conn->query("
  SELECT appt_time
  FROM appointments
  WHERE doctor_id = $doctor_id
    AND appt_date = '$date'
    AND status IN ('pending','confirmed')
");

$booked = [];
while ($r = $res->fetch_assoc()) {
  $booked[] = $r['appt_time'];
}


$slots = [];

for ($t = $start; $t < $end; $t += $step) {
  $timeFull = date("H:i:s", $t);
  $timeShort = substr($timeFull, 0, 5);

  
  if ($date == $today && $timeFull <= $nowTime) {
    continue;
  }

  $slots[] = [
    "time" => $timeShort,
    "available" => !in_array($timeFull, $booked)
  ];
}

echo json_encode($slots);
