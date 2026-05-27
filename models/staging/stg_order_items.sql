select
  id as order_item_id,
  order_id,
  product_id,
  quantity,
  unit_price
from {{ source('ecommerce_raw', 'order_items') }}
