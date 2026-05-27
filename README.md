# Analytics Engineer Technical Review

This repository models an e-commerce analytics pipeline built from a simulated external orders API.

Source tables:
- `orders`
- `customers`
- `order_items`
- `products`
- `order_status_history`

The ingestion layer lands raw order payloads and dbt builds staging, intermediate, and mart models used by finance and operations reporting.

The project is designed to be reviewed statically and should be understandable in a short live walkthrough.
