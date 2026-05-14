<?php

declare(strict_types=1);

namespace App\Models;

class TicketType
{
    public function __construct(
        public readonly int    $id,
        public readonly int    $eventId,
        public readonly string $name,
        public readonly float  $price,
        public readonly int    $quantity,
        public readonly int    $available,
    ) {}

    public function toArray(): array
    {
        return [
            'id'        => $this->id,
            'event_id'  => $this->eventId,
            'name'      => $this->name,
            'price'     => $this->price,
            'quantity'  => $this->quantity,
            'available' => $this->available,
        ];
    }
}
