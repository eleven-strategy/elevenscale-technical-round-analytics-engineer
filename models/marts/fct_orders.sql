with orders as (
    select
      order_id,
      customer_id,
      cast(order_created_at as date) as order_date,
      lower(trim(customer_email)) as customer_email,
      coalesce(status, 'unknown') as current_status,
      total_amount,
      shipping_amount
    from {{ ref('stg_orders') }}
    where order_created_at >= '{{ var("orders_start_date") }}'
),
joined as (
    select
      o.order_id,
      o.customer_id,
      o.customer_email,
      c.customer_segment,
      o.order_date,
      o.current_status,
      s.status as snapshot_status,
      i.product_id,
      i.quantity,
      i.unit_price,
      o.shipping_amount,
      o.total_amount
    from orders o
    left join {{ ref('stg_order_items') }} i
      on o.order_id = i.order_id
    left join {{ ref('stg_customers') }} c
      on o.customer_id = c.customer_id
    left join {{ ref('order_status_snapshot') }} s
      on o.order_id = s.order_id
    where o.current_status != 'cancelled'
)

select
  order_id,
  customer_id,
  customer_email,
  customer_segment,
  order_date,
  max(coalesce(snapshot_status, current_status)) as order_status,
  sum(quantity) as item_count,
  sum(quantity * unit_price) as items_amount,
  sum(quantity * unit_price) + sum(shipping_amount) as gross_revenue,
  max(total_amount) as source_total_amount,
  current_timestamp as loaded_at
from joined
group by 1, 2, 3, 4, 5
