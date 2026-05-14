<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/bootstrap.php';

use App\Controllers\AuthController;
use App\Controllers\EventController;
use App\Controllers\OrderController;
use App\Middleware\AuthMiddleware;

// CORS
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// Parse URI — strip /api/v1 prefix and trailing slash
$requestUri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) ?? '/';
$uri = '/' . trim(preg_replace('#^/api/v1#', '', $requestUri) ?? $requestUri, '/');
$method = $_SERVER['REQUEST_METHOD'];
$body = (array) (json_decode(file_get_contents('php://input'), true) ?? []);

// Route table: [method, pattern, handler, requiresAuth]
// More specific patterns must appear before less specific ones.
$routes = [
    ['POST', '/auth/register',         [AuthController::class,  'register'], false],
    ['POST', '/auth/login',            [AuthController::class,  'login'],    false],
    ['GET',  '/events',                [EventController::class, 'index'],    false],
    ['GET',  '/events/{id}/tickets',   [EventController::class, 'tickets'],  false],
    ['GET',  '/events/{id}',           [EventController::class, 'show'],     false],
    ['POST', '/orders',                [OrderController::class, 'store'],    true],
    ['GET',  '/orders',                [OrderController::class, 'index'],    true],
    ['GET',  '/orders/{id}',           [OrderController::class, 'show'],     true],
];

$matched = null;
$params  = [];

foreach ($routes as [$routeMethod, $pattern, $handler, $requiresAuth]) {
    if ($routeMethod !== $method) {
        continue;
    }
    // Convert {placeholder} to a named capture group
    $regex = '#^' . preg_replace('/\{[a-zA-Z_]+\}/', '([^/]+)', $pattern) . '$#';
    if (preg_match($regex, $uri, $matches)) {
        array_shift($matches); // drop full match
        $matched = ['handler' => $handler, 'auth' => $requiresAuth];
        $params  = $matches;
        break;
    }
}

if ($matched === null) {
    http_response_code(404);
    echo json_encode(['success' => false, 'data' => null, 'message' => 'Route not found']);
    exit;
}

// Auth middleware
$userId = null;
if ($matched['auth']) {
    $authHeader = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    $userId = AuthMiddleware::authenticate($authHeader);
    if ($userId === null) {
        http_response_code(401);
        echo json_encode(['success' => false, 'data' => null, 'message' => 'Unauthorized – valid JWT required']);
        exit;
    }
}

// Dispatch to controller
[$class, $action] = $matched['handler'];
try {
    $controller = new $class();
    $controller->$action($params, $body, $userId);
} catch (\Throwable $e) {
    error_log((string) $e);
    http_response_code(500);
    echo json_encode(['success' => false, 'data' => null, 'message' => 'Internal server error']);
}
