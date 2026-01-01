<?php
require "db.php";
$data=json_decode(file_get_contents("php://input"),true);

$stmt=$conn->prepare("
 UPDATE appointments SET status=? WHERE id=?
");
$stmt->bind_param("si",$data['status'],$data['id']);
echo json_encode(["success"=>$stmt->execute()]);
