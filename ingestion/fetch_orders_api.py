import json
import logging
import os
from pathlib import Path

import requests

API_URL = os.getenv("ORDERS_API_URL", "https://api.demo-shop.local/v1/orders")
API_TOKEN = os.getenv("ORDERS_API_TOKEN", "dev-token")
OUTPUT_FILE = Path(os.getenv("ORDERS_OUTPUT_FILE", "data/raw/orders.jsonl"))
PAGE_SIZE = int(os.getenv("ORDERS_PAGE_SIZE", "200"))
REQUEST_TIMEOUT = 30
DEFAULT_STATUS = "new"


def build_session():
    session = requests.Session()
    session.headers.update({"Authorization": f"Bearer {API_TOKEN}"})
    return session


def fetch_page(session, page):
    response = session.get(
        API_URL,
        params={"page": page, "page_size": PAGE_SIZE},
        timeout=REQUEST_TIMEOUT,
    )
    response.raise_for_status()
    return response.json()


def normalize_order(order):
    customer = order.get("customer", {})
    order["customer_email"] = customer.get("email", "").strip().lower()
    order["status"] = order.get("status", DEFAULT_STATUS).lower()
    return order


def write_orders(orders):
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    with OUTPUT_FILE.open("a", encoding="utf-8") as file_handle:
        for order in orders:
            file_handle.write(json.dumps(order) + "\n")


def main():
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
    session = build_session()
    page = 1
    total = 0

    while True:
        payload = fetch_page(session, page)
        orders = [normalize_order(order) for order in payload.get("orders", [])]

        if not orders:
            break

        write_orders(orders)
        total += len(orders)
        logging.info("wrote page %s with %s orders", page, len(orders))

        if payload.get("next_page") is None:
            break

        page = payload["next_page"]

    logging.info("saved %s orders to %s", total, OUTPUT_FILE)


if __name__ == "__main__":
    main()
