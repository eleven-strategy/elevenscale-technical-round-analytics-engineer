select
  order_id,
  sum(quantity) as item_count,
  count(distinct product_id) as distinct_products,
  sum(quantity * unit_price) as gross_item_amount
from {{ ref('stg_order_items') }}
group by 1
