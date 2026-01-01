<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require "db.php";
$data = json_decode(file_get_contents("php://input"), true);

$email = $data['email'];
$pass = $data['password'];

$stmt = $conn->prepare("SELECT * FROM users WHERE email=?");
$stmt->bind_param("s",$email);
$stmt->execute();
$user = $stmt->get_result()->fetch_assoc();

if ($user && password_verify($pass,$user['password_hash'])) {
  unset($user['password_hash']);
  echo json_encode(["success"=>true,"user"=>$user]);
} else {
  echo json_encode(["success"=>false]);
}
