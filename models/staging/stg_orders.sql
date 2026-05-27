select
  id as order_id,
  customer_id,
  lower(trim(customer_email)) as customer_email,
  lower(status) as status,
  created_at as order_created_at,
  updated_at,
  total_amount,
  shipping_amount,
  discount_amount
from {{ source('ecommerce_raw', 'orders') }}
