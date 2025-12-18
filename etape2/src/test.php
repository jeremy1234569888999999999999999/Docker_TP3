<?php
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

$host = 'data';
$user = 'tp3user';
$pass = 'tp3pass';
$db   = 'tp3';

$mysqli = new mysqli($host, $user, $pass, $db);
$mysqli->set_charset('utf8mb4');

$mysqli->query("UPDATE counter SET value = value + 1 WHERE id = 1");
$res = $mysqli->query("SELECT value FROM counter WHERE id = 1");
$row = $res->fetch_assoc();

header('Content-Type: text/plain; charset=utf-8');
echo "Counter = " . $row['value'] . PHP_EOL;
