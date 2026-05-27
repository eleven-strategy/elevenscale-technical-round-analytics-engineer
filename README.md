# Analytics Engineer Technical Review

This repository models an e-commerce analytics workflow based on a simulated orders API.

Source tables:
- `orders`
- `customers`
- `order_items`
- `products`
- `order_status_history`

The ingestion layer lands raw order payloads, then dbt builds staging, intermediate, and mart models used by reporting teams.

The project is intentionally small enough to review quickly while still reflecting a realistic analytics codebase.
