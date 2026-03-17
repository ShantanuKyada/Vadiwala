<?php
include "db.php";

$data = json_decode(file_get_contents("php://input"), true);

$name = $data['name'];
$price = $data['price'];
$quantity = $data['quantity'];

$stmt = $conn->prepare(
  "INSERT INTO items (name, price, quantity) VALUES (?, ?, ?)"
);
$stmt->bind_param("sdi", $name, $price, $quantity);
$stmt->execute();

echo json_encode(["status" => true]);
?>
