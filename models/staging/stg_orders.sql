select
  id as order_id,
  customer_id,
  customer_email,
  status,
  created_at as order_created_at,
  updated_at,
  total_amount,
  shipping_amount,
  discount_amount
from {{ source('ecommerce_raw', 'orders') }}
