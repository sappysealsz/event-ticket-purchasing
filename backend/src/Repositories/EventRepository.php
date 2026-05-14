<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Database\Connection;
use PDO;

class EventRepository
{
    private PDO $db;

    public function __construct()
    {
        $this->db = Connection::getInstance();
    }

    /** Returns upcoming events with the lowest ticket price attached. */
    public function findAll(): array
    {
        $stmt = $this->db->query(
            'SELECT e.*, MIN(tt.price) AS min_price
               FROM events e
          LEFT JOIN ticket_types tt ON tt.event_id = e.id
              WHERE e.event_date >= NOW()
           GROUP BY e.id
           ORDER BY e.event_date ASC'
        );
        return $stmt->fetchAll();
    }

    public function findById(int $id): ?array
    {
        $stmt = $this->db->prepare('SELECT * FROM events WHERE id = ?');
        $stmt->execute([$id]);
        return $stmt->fetch() ?: null;
    }
}
