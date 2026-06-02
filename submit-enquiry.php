<?php
declare(strict_types=1);

const ENQUIRY_EMAIL = 'info@digitaleyeuk.com';

function wants_json(): bool
{
    $accept = $_SERVER['HTTP_ACCEPT'] ?? '';
    return strpos(strtolower($accept), 'application/json') !== false;
}

function respond(int $status, array $payload): void
{
    http_response_code($status);

    if (wants_json()) {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode($payload);
        return;
    }

    header('Content-Type: text/html; charset=utf-8');
    $title = $payload['ok'] ? 'Thank you' : 'Sorry';
    $message = htmlspecialchars((string) ($payload['message'] ?? ''), ENT_QUOTES, 'UTF-8');
    echo '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>' . $title . '</title></head><body>';
    echo '<main style="font-family:Arial,sans-serif;max-width:720px;margin:80px auto;padding:24px;line-height:1.5">';
    echo '<h1>' . $title . '</h1><p>' . $message . '</p><p><a href="index.html#contact">Return to contact form</a></p>';
    echo '</main></body></html>';
}

function field(string $key): string
{
    return trim((string) ($_POST[$key] ?? ''));
}

function safe_header(string $value): string
{
    return str_replace(["\r", "\n"], '', $value);
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(405, [
        'ok' => false,
        'message' => 'Please submit the contact form.',
    ]);
    exit;
}

$firstName = field('firstName');
$lastName = field('lastName');
$email = field('email');
$phone = field('phone');
$service = field('service');
$message = field('message');

$missing = [];
foreach ([
    'First name' => $firstName,
    'Last name' => $lastName,
    'Email' => $email,
    'Phone/Mobile' => $phone,
    'Service' => $service,
    'Message' => $message,
] as $label => $value) {
    if ($value === '') {
        $missing[] = $label;
    }
}

if ($missing !== []) {
    respond(422, [
        'ok' => false,
        'message' => 'Please complete: ' . implode(', ', $missing) . '.',
    ]);
    exit;
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    respond(422, [
        'ok' => false,
        'message' => 'Please enter a valid email address.',
    ]);
    exit;
}

try {
    $dataDir = __DIR__ . DIRECTORY_SEPARATOR . 'data';
    if (!is_dir($dataDir) && !mkdir($dataDir, 0755, true) && !is_dir($dataDir)) {
        throw new RuntimeException('Could not create data directory.');
    }

    $pdo = new PDO('sqlite:' . $dataDir . DIRECTORY_SEPARATOR . 'enquiries.sqlite');
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $pdo->exec(
        'CREATE TABLE IF NOT EXISTS enquiries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL,
            email TEXT NOT NULL,
            phone TEXT NOT NULL,
            service TEXT NOT NULL,
            message TEXT NOT NULL,
            ip_address TEXT,
            user_agent TEXT,
            created_at TEXT NOT NULL
        )'
    );

    $createdAt = gmdate('Y-m-d H:i:s');
    $statement = $pdo->prepare(
        'INSERT INTO enquiries
            (first_name, last_name, email, phone, service, message, ip_address, user_agent, created_at)
         VALUES
            (:first_name, :last_name, :email, :phone, :service, :message, :ip_address, :user_agent, :created_at)'
    );
    $statement->execute([
        ':first_name' => $firstName,
        ':last_name' => $lastName,
        ':email' => $email,
        ':phone' => $phone,
        ':service' => $service,
        ':message' => $message,
        ':ip_address' => $_SERVER['REMOTE_ADDR'] ?? '',
        ':user_agent' => substr((string) ($_SERVER['HTTP_USER_AGENT'] ?? ''), 0, 500),
        ':created_at' => $createdAt,
    ]);

    $subject = safe_header('Website enquiry - ' . $service);
    $body = implode("\n", [
        'New website enquiry from Digital Eye Security Systems Ltd.',
        '',
        'Name: ' . $firstName . ' ' . $lastName,
        'Email: ' . $email,
        'Phone/Mobile: ' . $phone,
        'Service: ' . $service,
        'Submitted: ' . $createdAt . ' UTC',
        '',
        'Message:',
        $message,
    ]);
    $headers = [
        'From: Digital Eye Website <no-reply@digitaleyeuk.com>',
        'Reply-To: ' . safe_header($email),
        'Content-Type: text/plain; charset=UTF-8',
    ];

    if (!mail(ENQUIRY_EMAIL, $subject, $body, implode("\r\n", $headers))) {
        respond(500, [
            'ok' => false,
            'message' => 'Your enquiry was saved, but the email could not be sent. Please call 07407 400744.',
        ]);
        exit;
    }

    respond(200, [
        'ok' => true,
        'message' => 'Thank you. Your enquiry has been saved and emailed to our team.',
    ]);
} catch (Throwable $exception) {
    error_log('Digital Eye enquiry error: ' . $exception->getMessage());
    respond(500, [
        'ok' => false,
        'message' => 'Sorry, the enquiry could not be saved. Please call 07407 400744 or email info@digitaleyeuk.com.',
    ]);
}
