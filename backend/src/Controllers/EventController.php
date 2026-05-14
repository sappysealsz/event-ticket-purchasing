<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Services\EventService;

class EventController
{
    private EventService $service;

    public function __construct()
    {
        $this->service = new EventService();
    }

    public function index(array $params, array $body, ?int $userId): void
    {
        $events = $this->service->getAll();
        echo json_encode(['success' => true, 'data' => $events, 'message' => 'Events retrieved successfully']);
    }

    public function show(array $params, array $body, ?int $userId): void
    {
        $event = $this->service->getById((int) $params[0]);
        if ($event === null) {
            http_response_code(404);
            echo json_encode(['success' => false, 'data' => null, 'message' => 'Event not found']);
            return;
        }
        echo json_encode(['success' => true, 'data' => $event, 'message' => 'Event retrieved successfully']);
    }

    public function tickets(array $params, array $body, ?int $userId): void
    {
        $tickets = $this->service->getTickets((int) $params[0]);
        if ($tickets === null) {
            http_response_code(404);
            echo json_encode(['success' => false, 'data' => null, 'message' => 'Event not found']);
            return;
        }
        echo json_encode(['success' => true, 'data' => $tickets, 'message' => 'Ticket types retrieved successfully']);
    }
}
