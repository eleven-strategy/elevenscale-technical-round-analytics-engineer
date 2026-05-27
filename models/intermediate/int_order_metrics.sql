select
  order_id,
  sum(quantity) as item_count,
  sum(quantity * unit_price) as item_amount
from {{ ref('stg_order_items') }}
group by 1
