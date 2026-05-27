with orders as (
    select
      order_id,
      customer_id,
      customer_email,
      order_created_at,
      total_amount,
      shipping_amount,
      discount_amount
    from {{ ref('stg_orders') }}
    where order_created_at >= '{{ var("recent_orders_start_date") }}'
),
latest_status as (
    select
      order_id,
      status,
      dbt_valid_from as status_changed_at
    from {{ ref('order_status_snapshot') }}
    where dbt_valid_to is null
),
customer_sequence as (
    select
      order_id,
      customer_id,
      dense_rank() over (
        partition by customer_id
        order by cast(order_created_at as date)
      ) as customer_order_number
    from orders
)

select
  o.order_id,
  coalesce(o.customer_id, c.customer_id) as customer_id,
  cast(o.order_created_at as date) as order_date,
  ls.status as current_status,
  om.item_count,
  om.distinct_products,
  om.gross_item_amount,
  o.discount_amount,
  o.shipping_amount,
  o.total_amount as order_total_amount,
  case
    when coalesce(om.item_count, 0) = 0 then null
    else round(o.total_amount / om.item_count, 2)
  end as average_item_value,
  cs.customer_order_number,
  case
    when ls.status in ('cancelled', 'returned') then 0
    else o.total_amount
  end as recognized_revenue
from orders o
left join latest_status ls
  on o.order_id = ls.order_id
left join {{ ref('int_order_metrics') }} om
  on o.order_id = om.order_id
left join {{ ref('stg_customers') }} c
  on o.customer_email = c.email
left join customer_sequence cs
  on o.order_id = cs.order_id
