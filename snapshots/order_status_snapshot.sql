{% snapshot order_status_snapshot %}

{{
  config(
    target_schema='analytics',
    unique_key='customer_id',
    strategy='check',
    check_cols='all'
  )
}}

select
  order_id,
  customer_id,
  status,
  order_created_at,
  total_amount,
  shipping_amount,
  discount_amount,
  customer_email,
  updated_at
from {{ ref('stg_orders') }}

{% endsnapshot %}
