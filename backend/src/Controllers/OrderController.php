<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Services\OrderService;

class OrderController
{
    private OrderService $service;

    public function __construct()
    {
        $this->service = new OrderService();
    }

    public function store(array $params, array $body, ?int $userId): void
    {
        $items = $body['items'] ?? [];
        if (!is_array($items)) {
            http_response_code(422);
            echo json_encode(['success' => false, 'data' => null, 'message' => 'items must be an array']);
            return;
        }

        $result = $this->service->createOrder((int) $userId, $items);

        if (!empty($result['error'])) {
            http_response_code($result['code']);
            echo json_encode(['success' => false, 'data' => null, 'message' => $result['message']]);
            return;
        }

        http_response_code(201);
        echo json_encode(['success' => true, 'data' => $result, 'message' => 'Order placed successfully']);
    }

    public function index(array $params, array $body, ?int $userId): void
    {
        $orders = $this->service->getUserOrders((int) $userId);
        echo json_encode(['success' => true, 'data' => $orders, 'message' => 'Orders retrieved successfully']);
    }

    public function show(array $params, array $body, ?int $userId): void
    {
        $order = $this->service->getOrderById((int) $params[0], (int) $userId);
        if ($order === null) {
            http_response_code(404);
            echo json_encode(['success' => false, 'data' => null, 'message' => 'Order not found']);
            return;
        }
        echo json_encode(['success' => true, 'data' => $order, 'message' => 'Order retrieved successfully']);
    }
}
