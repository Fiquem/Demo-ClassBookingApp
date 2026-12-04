<?php

declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Accept, Content-Type');

$method = $_SERVER['REQUEST_METHOD'];
$requestPath = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$path = $requestPath === null ? '/' : rtrim($requestPath, '/');

if ($method === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($path === '/api/classes') {
    requireGet($method);

    $month = new DateTimeImmutable(
        'first day of this month',
        new DateTimeZone('UTC'),
    );
    $classes = [
        classOffering($month, 8, 9, 0, 'morning-yoga', 'Morning Yoga'),
        classOffering(
            $month,
            8,
            18,
            0,
            'pilates-fundamentals',
            'Pilates Fundamentals',
        ),
        classOffering($month, 18, 12, 30, 'hiit-express', 'HIIT Express'),
        classOffering($month, 26, 17, 30, 'evening-spin', 'Evening Spin'),
        classOffering(
            $month,
            26,
            19,
            0,
            'restorative-yoga',
            'Restorative Yoga',
        ),
    ];

    respond(200, ['data' => $classes]);
}

if (preg_match('#^/api/users/([^/]+)$#', $path, $matches) === 1) {
    requireGet($method);
    $userId = rawurldecode($matches[1]);
    $users = [
        'demo-user-1' => [
            'id' => 'demo-user-1',
            'fullName' => 'Alex Morgan',
            'email' => 'alex.morgan@example.com',
            'dateOfBirth' => '1992-06-15',
        ],
        'demo-user-2' => [
            'id' => 'demo-user-2',
            'fullName' => 'Jamie Taylor',
            'email' => 'jamie.taylor@example.com',
            'dateOfBirth' => '1988-11-24',
        ],
    ];

    if (!isset($users[$userId])) {
        respond(404, ['error' => 'User not found.']);
    }

    respond(200, ['data' => $users[$userId]]);
}

respond(404, ['error' => 'Resource not found.']);

function requireGet(string $method): void
{
    if ($method === 'GET') {
        return;
    }

    header('Allow: GET, OPTIONS');
    respond(405, ['error' => 'Method not allowed.']);
}

function classOffering(
    DateTimeImmutable $month,
    int $day,
    int $hour,
    int $minute,
    string $slug,
    string $name,
): array {
    $startsAt = $month->setDate(
        (int) $month->format('Y'),
        (int) $month->format('m'),
        $day,
    )->setTime($hour, $minute);

    return [
        'id' => $slug . '-' . $startsAt->format('Y-m-d'),
        'name' => $name,
        'startsAt' => $startsAt->format('Y-m-d\TH:i:s'),
    ];
}

function respond(int $status, array $body): never
{
    http_response_code($status);
    echo json_encode($body, JSON_THROW_ON_ERROR);
    exit;
}
