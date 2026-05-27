with customers as (
    select * from {{ ref('stg_customers') }}
),
orders as (
    select customer_id, max(order_created_at) as last_order_at
    from {{ ref('stg_orders') }}
    group by 1
)

select
  c.customer_id,
  c.email,
  c.first_name,
  c.last_name,
  c.customer_segment,
  o.last_order_at
from customers c
left join orders o
  on c.customer_id = o.customer_id
