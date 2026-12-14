SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type,
    character_maximum_length,
    numeric_precision,
    numeric_scale,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN (
      'customers',
      'sellers',
      'categories',
      'orders',
      'products',
      'order_items',
      'payments',
      'reviews'
  )
ORDER BY
    table_name,
    ordinal_position;