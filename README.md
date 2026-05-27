# Analytics Engineer Technical Review

This repository models a small e-commerce domain built from a simulated external API.

Source tables:
- `orders`
- `customers`
- `order_items`
- `products`
- `order_status_history`

The ingestion script loads raw order data from the API, then dbt builds staging, intermediate, and mart models for BI reporting.

The goal of the project is to provide a reviewable analytics codebase rather than a runnable production setup.
