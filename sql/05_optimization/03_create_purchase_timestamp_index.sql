CREATE INDEX idx_orders_purchase_timestamp
ON public.orders (order_purchase_timestamp);

ANALYZE public.orders;