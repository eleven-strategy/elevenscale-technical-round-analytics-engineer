with customers as (
    select * from {{ ref('stg_customers') }}
),
order_rollup as (
    select
      customer_id,
      count(*) as customer_order_count,
      min(order_created_at) as first_order_at,
      max(order_created_at) as last_order_at,
      sum(total_amount) as lifetime_revenue
    from {{ ref('stg_orders') }}
    group by 1
)

select
  c.customer_id,
  c.email,
  c.first_name,
  c.last_name,
  c.customer_segment,
  o.customer_order_count,
  o.first_order_at,
  o.last_order_at,
  o.lifetime_revenue
from customers c
left join order_rollup o
  on c.customer_id = o.customer_id
