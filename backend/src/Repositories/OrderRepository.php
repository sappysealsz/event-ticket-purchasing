<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Database\Connection;
use PDO;

class OrderRepository
{
    private PDO $db;

    public function __construct()
    {
        $this->db = Connection::getInstance();
    }

    public function getDb(): PDO
    {
        return $this->db;
    }

    public function create(int $userId, float $totalAmount, string $status = 'paid'): int
    {
        $stmt = $this->db->prepare(
            'INSERT INTO orders (user_id, total_amount, status) VALUES (?, ?, ?)'
        );
        $stmt->execute([$userId, $totalAmount, $status]);
        return (int) $this->db->lastInsertId();
    }

    public function createItem(int $orderId, int $ticketTypeId, int $quantity, float $unitPrice): void
    {
        $stmt = $this->db->prepare(
            'INSERT INTO order_items (order_id, ticket_type_id, quantity, unit_price) VALUES (?, ?, ?, ?)'
        );
        $stmt->execute([$orderId, $ticketTypeId, $quantity, $unitPrice]);
    }

    public function findByUserId(int $userId): array
    {
        $stmt = $this->db->prepare(
            'SELECT * FROM orders WHERE user_id = ? ORDER BY created_at DESC'
        );
        $stmt->execute([$userId]);
        return $stmt->fetchAll();
    }

    public function findById(int $id): ?array
    {
        $stmt = $this->db->prepare('SELECT * FROM orders WHERE id = ?');
        $stmt->execute([$id]);
        return $stmt->fetch() ?: null;
    }

    public function findItemsByOrderId(int $orderId): array
    {
        $stmt = $this->db->prepare(
            'SELECT oi.*, tt.name AS ticket_name, e.title AS event_title
               FROM order_items oi
               JOIN ticket_types tt ON tt.id = oi.ticket_type_id
               JOIN events e        ON e.id  = tt.event_id
              WHERE oi.order_id = ?'
        );
        $stmt->execute([$orderId]);
        return $stmt->fetchAll();
    }
}
