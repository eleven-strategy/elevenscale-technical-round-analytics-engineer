select
  id as product_id,
  sku,
  product_name,
  category
from {{ source('ecommerce_raw', 'products') }}
