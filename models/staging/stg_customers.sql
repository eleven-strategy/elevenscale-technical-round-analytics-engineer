select
  id as customer_id,
  lower(trim(email)) as email,
  first_name,
  last_name,
  created_at as customer_created_at,
  segment as customer_segment
from {{ source('ecommerce_raw', 'customers') }}
