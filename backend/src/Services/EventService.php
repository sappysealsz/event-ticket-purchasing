<?php

declare(strict_types=1);

namespace App\Services;

use App\Repositories\EventRepository;
use App\Repositories\TicketRepository;

class EventService
{
    private EventRepository  $eventRepo;
    private TicketRepository $ticketRepo;

    public function __construct()
    {
        $this->eventRepo  = new EventRepository();
        $this->ticketRepo = new TicketRepository();
    }

    public function getAll(): array
    {
        return $this->eventRepo->findAll();
    }

    /** Returns event row with ticket_types embedded. */
    public function getById(int $id): ?array
    {
        $event = $this->eventRepo->findById($id);
        if ($event === null) {
            return null;
        }
        $event['ticket_types'] = $this->ticketRepo->findByEventId($id);
        return $event;
    }

    /** Returns ticket types for an event, or null if event not found. */
    public function getTickets(int $eventId): ?array
    {
        if ($this->eventRepo->findById($eventId) === null) {
            return null;
        }
        return $this->ticketRepo->findByEventId($eventId);
    }
}
