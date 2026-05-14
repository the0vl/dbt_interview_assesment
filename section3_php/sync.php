<?php

class Sync
{
    private array $data = [];

    public function load(): void
    {
        $path = 'orders.json';
        $this->data = json_decode(file_get_contents($path), true);
    }

    public function format(): array
    {
$flattenedData = [];

        foreach ($this->data as $order) {
            // Check if line_items exists; if not, skip to next order
            $items = $order['line_items'] ?? [];

            foreach ($items as $item) {
                // We create a new "flat" entry for EVERY single line item
                $flattenedData[] = [
                    // Top-level Order Data
                    'order_id'         => $order['id'] ?? null,
                    'order_name'       => $order['name'] ?? null,
                    'status'           => $order['status'] ?? null,
                    'fulfillment_status' => $order['fulfillment'] ?? null,
                    'currency'         => $order['currency'] ?? null,
                    'total_order_cost'  => $order['total'] ?? 0.00,

                    // Flattened Customer Object
                    'customer_id'      => $order['customer']['id'] ?? null,
                    'customer_name'    => $order['customer']['name'] ?? null,
                    'customer_email'   => $order['customer']['email'] ?? null,
                    'customer_order_count' => $order['customer']['orders_count'] ?? 0,

                    // Flattened Shipping Object
                    'city'    => $order['shipping_address']['city'] ?? null,
                    'country_code'     => $order['shipping_address']['country_code'] ?? null,
                    'post_code'     => $order['shipping_address']['zip'] ?? null,

                    // Line Item Data (The "Grain" of this array)
                    'sku'              => $item['sku'] ?? null,
                    'item_title'       => $item['title'] ?? null,
                    'item_quantity'         => $item['qty'] ?? 0,
                    'item_price'       => $item['price'] ?? 0.00,

                    // Flattened Discount Object
                    'discount_code'    => $order['discount']['code'] ?? 'NONE',
                    'discount_amount'  => $order['discount']['amount'] ?? 0.00,
                ];
            }
        }

        // Overwrite the original nested data with the new flat array
        $this->data = $flattenedData;
        return $this->data;
    }

    public function print(): void
    {
        echo json_encode($this->data, JSON_PRETTY_PRINT);
    }
}

$sync = new Sync();
$sync->load();
$sync->format();
$sync->print();