<?php

declare(strict_types=1);

namespace App\Models;

class OrderItem
{
    public function __construct(
        public readonly int     $id,
        public readonly int     $orderId,
        public readonly int     $ticketTypeId,
        public readonly int     $quantity,
        public readonly float   $unitPrice,
        public readonly ?string $ticketName  = null,
        public readonly ?string $eventTitle  = null,
    ) {}

    public function toArray(): array
    {
        return [
            'id'             => $this->id,
            'order_id'       => $this->orderId,
            'ticket_type_id' => $this->ticketTypeId,
            'quantity'       => $this->quantity,
            'unit_price'     => $this->unitPrice,
            'ticket_name'    => $this->ticketName,
            'event_title'    => $this->eventTitle,
        ];
    }
}

class Order
{
    public function __construct(
        public readonly int    $id,
        public readonly int    $userId,
        public readonly float  $totalAmount,
        public readonly string $status,
        public readonly string $createdAt,
        public readonly array  $items = [],
    ) {}

    public function toArray(): array
    {
        $data = [
            'id'           => $this->id,
            'user_id'      => $this->userId,
            'total_amount' => $this->totalAmount,
            'status'       => $this->status,
            'created_at'   => $this->createdAt,
        ];
        if (!empty($this->items)) {
            $data['items'] = array_map(fn(OrderItem $i) => $i->toArray(), $this->items);
        }
        return $data;
    }
}
