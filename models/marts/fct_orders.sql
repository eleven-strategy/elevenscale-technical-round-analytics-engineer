with orders as (
    select
      order_id,
      customer_id,
      order_created_at,
      status as order_status,
      total_amount,
      shipping_amount,
      discount_amount
    from {{ ref('stg_orders') }}
),
current_status as (
    select
      order_id,
      status,
      dbt_valid_from as status_changed_at
    from {{ ref('order_status_snapshot') }}
    where dbt_valid_to is null
),
order_metrics as (
    select order_id, item_count, distinct_products, gross_item_amount
    from {{ ref('int_order_metrics') }}
),
assembled as (
    select
      o.order_id,
      o.customer_id,
      cast(o.order_created_at as date) as order_date,
      coalesce(cs.status, o.order_status) as current_status,
      cs.status_changed_at,
      om.item_count,
      om.distinct_products,
      om.gross_item_amount,
      o.shipping_amount,
      o.discount_amount,
      o.total_amount as order_total_amount,
      case when coalesce(cs.status, o.order_status) in ('paid', 'shipped', 'delivered') then o.total_amount else 0 end as recognized_revenue,
      case when o.total_amount >= {{ var("high_value_order_threshold") }} then true else false end as is_high_value_order
    from orders o
    left join current_status cs
      on o.order_id = cs.order_id
    left join order_metrics om
      on o.order_id = om.order_id
),
final as (
    select
      *,
      row_number() over (partition by customer_id order by order_date) as customer_order_number,
      sum(recognized_revenue) over (partition by customer_id order by order_date rows between unbounded preceding and current row) as cumulative_customer_revenue
    from assembled
)

select
  order_id,
  customer_id,
  order_date,
  current_status,
  status_changed_at,
  item_count,
  distinct_products,
  gross_item_amount,
  shipping_amount,
  discount_amount,
  order_total_amount,
  recognized_revenue,
  is_high_value_order,
  customer_order_number,
  cumulative_customer_revenue
from final
where current_status != 'draft'
