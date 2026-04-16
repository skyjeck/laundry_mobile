<?php
require_once "/Applications/XAMPP/xamppfiles/htdocs/freshclean/includes/db.php";

$result = $conn->query("DESCRIBE users");
if ($result) {
    while ($row = $result->fetch_assoc()) {
        print_r($row);
    }
} else {
    echo "Error: " . $conn->error;
}
?>
