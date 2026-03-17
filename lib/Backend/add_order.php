<?php
/**
 * Vadiwala Order API
 * Path: /vadiwala_api/add_order.php
 */

// Allow cross-origin requests (CORS) - Important for Flutter development
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");

// Handle preflight OPTIONS request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// Database configuration
// Replace these with your actual credentials
$host     = "localhost";
$db_name  = "vadiwala_db";
$username = "root";
$password = "";

try {
    $conn = new mysqli($host, $username, $password, $db_name);
    if ($conn->connect_error) {
        throw new Exception("Connection failed: " . $conn->connect_error);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["status" => false, "message" => "Database connection error"]);
    exit;
}

// Read JSON input
$data = json_decode(file_get_contents("php://input"), true);

// Basic validation
if (
    empty($data['customerName']) ||
    empty($data['foodItemId'])   ||
    empty($data['foodItemName']) ||
    empty($data['pricePerKg'])   ||
    empty($data['quantity'])
) {
    http_response_code(400);
    echo json_encode([
        "status"  => false,
        "message" => "Invalid input data. All fields are required."
    ]);
    exit;
}

$customerName = trim($data['customerName']);
$foodItemId   = (int)$data['foodItemId'];
$foodItemName = trim($data['foodItemName']);
$pricePerKg   = (float)$data['pricePerKg'];
$quantity     = (float)$data['quantity'];
$totalAmount  = $pricePerKg * $quantity;

// 1. Insert order initially without order_number
$stmt = $conn->prepare(
    "INSERT INTO orders (order_number, customer_name, food_item_id, food_item_name, price_per_kg, quantity, total_amount)
     VALUES ('', ?, ?, ?, ?, ?, ?)"
);

$stmt->bind_param("sisddd", $customerName, $foodItemId, $foodItemName, $pricePerKg, $quantity, $totalAmount);

if (!$stmt->execute()) {
    http_response_code(500);
    echo json_encode(["status" => false, "message" => "Failed to save order to database"]);
    exit;
}

$orderId = $conn->insert_id;

// 2. Generate formatted Order Number (e.g., ORD-0001)
$orderNumber = "ORD-" . str_pad($orderId, 4, "0", STR_PAD_LEFT);

// 3. Update the record with the generated order number
$update = $conn->prepare("UPDATE orders SET order_number = ? WHERE id = ?");
$update->bind_param("si", $orderNumber, $orderId);
$update->execute();

// Return success response
echo json_encode([
    "status"      => true,
    "orderId"     => $orderId,
    "orderNumber" => $orderNumber,
    "message"     => "Order $orderNumber saved successfully"
]);

$stmt->close();
$update->close();
$conn->close();
?>