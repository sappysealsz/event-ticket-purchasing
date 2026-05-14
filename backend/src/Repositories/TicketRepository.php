<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Database\Connection;
use PDO;

class TicketRepository
{
    private PDO $db;

    public function __construct()
    {
        $this->db = Connection::getInstance();
    }

    public function findByEventId(int $eventId): array
    {
        $stmt = $this->db->prepare(
            'SELECT * FROM ticket_types WHERE event_id = ? ORDER BY price ASC'
        );
        $stmt->execute([$eventId]);
        return $stmt->fetchAll();
    }

    public function findById(int $id): ?array
    {
        $stmt = $this->db->prepare('SELECT * FROM ticket_types WHERE id = ?');
        $stmt->execute([$id]);
        return $stmt->fetch() ?: null;
    }

    /** Must be called inside an active transaction to ensure row-level locking. */
    public function findByIdForUpdate(int $id): ?array
    {
        $stmt = $this->db->prepare('SELECT * FROM ticket_types WHERE id = ? FOR UPDATE');
        $stmt->execute([$id]);
        return $stmt->fetch() ?: null;
    }

    public function decrementAvailable(int $id, int $quantity): void
    {
        $stmt = $this->db->prepare(
            'UPDATE ticket_types SET available = available - ? WHERE id = ?'
        );
        $stmt->execute([$quantity, $id]);
    }
}
