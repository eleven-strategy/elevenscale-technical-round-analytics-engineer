{% snapshot order_status_snapshot %}

{{
  config(
    target_schema='snapshots',
    unique_key='order_id',
    strategy='timestamp',
    updated_at='updated_at',
    invalidate_hard_deletes=false
  )
}}

select
  order_id,
  customer_id,
  status,
  total_amount,
  shipping_amount,
  discount_amount,
  updated_at
from {{ ref('stg_orders') }}
where status is not null

{% endsnapshot %}
