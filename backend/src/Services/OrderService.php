<?php

declare(strict_types=1);

namespace App\Services;

use App\Repositories\OrderRepository;
use App\Repositories\TicketRepository;

class OrderService
{
    private OrderRepository  $orderRepo;
    private TicketRepository $ticketRepo;

    public function __construct()
    {
        $this->orderRepo  = new OrderRepository();
        $this->ticketRepo = new TicketRepository();
    }

    /**
     * Creates an order inside a MySQL transaction with SELECT FOR UPDATE to prevent
     * race conditions (two users buying the last ticket simultaneously).
     * Unit prices are always read from the DB, never trusted from the client.
     */
    public function createOrder(int $userId, array $items): array
    {
        if (empty($items)) {
            return ['error' => true, 'code' => 422, 'message' => 'Order must contain at least one item'];
        }

        $db = $this->orderRepo->getDb();
        $db->beginTransaction();

        try {
            $total          = 0.0;
            $validatedItems = [];

            foreach ($items as $item) {
                $ticketTypeId = (int) ($item['ticket_type_id'] ?? 0);
                $quantity     = (int) ($item['quantity']       ?? 0);

                if ($ticketTypeId <= 0 || $quantity <= 0) {
                    $db->rollBack();
                    return ['error' => true, 'code' => 422, 'message' => 'Each item must have a valid ticket_type_id and quantity > 0'];
                }

                // Lock the row so concurrent requests cannot read a stale available count.
                $ticket = $this->ticketRepo->findByIdForUpdate($ticketTypeId);
                if ($ticket === null) {
                    $db->rollBack();
                    return ['error' => true, 'code' => 404, 'message' => "Ticket type $ticketTypeId not found"];
                }

                if ((int) $ticket['available'] < $quantity) {
                    $db->rollBack();
                    return [
                        'error'   => true,
                        'code'    => 409,
                        'message' => "Insufficient inventory for \"{$ticket['name']}\" (requested $quantity, available {$ticket['available']})",
                    ];
                }

                $unitPrice = (float) $ticket['price'];
                $total    += $unitPrice * $quantity;

                $validatedItems[] = [
                    'ticket_type_id' => $ticketTypeId,
                    'quantity'       => $quantity,
                    'unit_price'     => $unitPrice,
                ];
            }

            $orderId = $this->orderRepo->create($userId, round($total, 2), 'paid');

            foreach ($validatedItems as $vi) {
                $this->orderRepo->createItem($orderId, $vi['ticket_type_id'], $vi['quantity'], $vi['unit_price']);
                $this->ticketRepo->decrementAvailable($vi['ticket_type_id'], $vi['quantity']);
            }

            $db->commit();

            return ['order_id' => $orderId, 'total' => round($total, 2), 'status' => 'paid'];
        } catch (\Throwable $e) {
            $db->rollBack();
            throw $e;
        }
    }

    public function getUserOrders(int $userId): array
    {
        $orders = $this->orderRepo->findByUserId($userId);
        return array_map(function (array $order): array {
            $order['items'] = $this->orderRepo->findItemsByOrderId((int) $order['id']);
            return $order;
        }, $orders);
    }

    public function getOrderById(int $orderId, int $userId): ?array
    {
        $order = $this->orderRepo->findById($orderId);
        if ($order === null || (int) $order['user_id'] !== $userId) {
            return null;
        }
        $order['items'] = $this->orderRepo->findItemsByOrderId($orderId);
        return $order;
    }
}
