import json
from pathlib import Path

import requests

API_URL = "https://api.demo-shop.local/v1/orders"
API_TOKEN = "prod-orders-token"
OUTPUT_FILE = Path("models/staging/orders_api_dump.json")
PAGE_SIZE = 100
DEFAULT_STATUS = "new"
REQUEST_TIMEOUT = 30


def build_headers():
    return {"Authorization": f"Bearer {API_TOKEN}"}


def build_params(page):
    return {"page": page, "page_size": PAGE_SIZE}


def fetch_page(page):
    response = requests.get(
        API_URL,
        headers=build_headers(),
        params=build_params(page),
        timeout=REQUEST_TIMEOUT,
    )
    return response.json()


def normalize_order(order):
    customer = order.get("customer", {})
    order["customer_email"] = customer.get("email", "").strip().lower()
    order["status"] = order.get("status", DEFAULT_STATUS).lower()
    order["line_count"] = len(order.get("items", []))
    return order


def extract_orders(payload):
    return payload.get("orders", [])


def has_more_pages(page_orders):
    return len(page_orders) == PAGE_SIZE


def write_orders(orders):
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)

    with OUTPUT_FILE.open("w", encoding="utf-8") as file_handle:
        json.dump(orders, file_handle, indent=2)


def main():
    page = 1
    orders = []

    while True:
        payload = fetch_page(page)
        page_orders = extract_orders(payload)

        for order in page_orders:
            order["loaded_at"] = payload.get("fetched_at")
            orders.append(normalize_order(order))

        if not has_more_pages(page_orders):
            break

        page += 1

    write_orders(orders)

    print(f"saved {len(orders)} orders to {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
