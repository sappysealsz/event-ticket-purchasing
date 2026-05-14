<?php

declare(strict_types=1);

namespace App\Models;

class Event
{
    public function __construct(
        public readonly int     $id,
        public readonly string  $title,
        public readonly string  $description,
        public readonly string  $location,
        public readonly string  $eventDate,
        public readonly string  $imageUrl,
        public readonly ?float  $minPrice = null,
        public readonly array   $ticketTypes = [],
    ) {}

    public function toArray(): array
    {
        $data = [
            'id'          => $this->id,
            'title'       => $this->title,
            'description' => $this->description,
            'location'    => $this->location,
            'event_date'  => $this->eventDate,
            'image_url'   => $this->imageUrl,
        ];
        if ($this->minPrice !== null) {
            $data['min_price'] = $this->minPrice;
        }
        if (!empty($this->ticketTypes)) {
            $data['ticket_types'] = array_map(
                fn(TicketType $t) => $t->toArray(),
                $this->ticketTypes
            );
        }
        return $data;
    }
}
