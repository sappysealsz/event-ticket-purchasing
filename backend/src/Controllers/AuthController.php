<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Services\AuthService;

class AuthController
{
    private AuthService $service;

    public function __construct()
    {
        $this->service = new AuthService();
    }

    public function register(array $params, array $body, ?int $userId): void
    {
        $result = $this->service->register(
            $body['name']     ?? '',
            $body['email']    ?? '',
            $body['password'] ?? ''
        );

        if (!empty($result['error'])) {
            http_response_code($result['code']);
            echo json_encode(['success' => false, 'data' => null, 'message' => $result['message']]);
            return;
        }

        http_response_code(201);
        echo json_encode(['success' => true, 'data' => $result, 'message' => 'User registered successfully']);
    }

    public function login(array $params, array $body, ?int $userId): void
    {
        $result = $this->service->login(
            $body['email']    ?? '',
            $body['password'] ?? ''
        );

        if (!empty($result['error'])) {
            http_response_code($result['code']);
            echo json_encode(['success' => false, 'data' => null, 'message' => $result['message']]);
            return;
        }

        echo json_encode(['success' => true, 'data' => $result, 'message' => 'Login successful']);
    }
}
