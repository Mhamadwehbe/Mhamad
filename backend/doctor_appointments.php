<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}


require "db.php";

$res=$conn->query("
 SELECT a.id,u.name,a.appt_date,a.appt_time,a.status
 FROM appointments a
 JOIN users u ON u.id=a.patient_id
 ORDER BY appt_date,appt_time
");
echo json_encode($res->fetch_all(MYSQLI_ASSOC));
