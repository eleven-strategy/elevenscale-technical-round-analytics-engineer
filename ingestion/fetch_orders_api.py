import json
import logging
import os
from datetime import datetime, timedelta, timezone
from pathlib import Path

import requests
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

API_URL = os.environ["ORDERS_API_URL"]
API_TOKEN = os.environ["ORDERS_API_TOKEN"]
OUTPUT_ROOT = Path(os.getenv("ORDERS_OUTPUT_ROOT", "data/raw/orders"))
PAGE_SIZE = int(os.getenv("ORDERS_PAGE_SIZE", "200"))
WINDOW_DAYS = int(os.getenv("ORDERS_WINDOW_DAYS", "1"))
REQUEST_TIMEOUT = 30


def build_session():
    retry = Retry(
        total=3,
        backoff_factor=1,
        status_forcelist=[429, 500, 502, 503, 504],
        allowed_methods=["GET"],
    )
    session = requests.Session()
    session.headers.update({"Authorization": f"Bearer {API_TOKEN}"})
    adapter = HTTPAdapter(max_retries=retry)
    session.mount("https://", adapter)
    session.mount("http://", adapter)
    return session


def fetch_orders(session, updated_after):
    next_page = 1

    while next_page:
        response = session.get(
            API_URL,
            params={
                "updated_after": updated_after,
                "page": next_page,
                "page_size": PAGE_SIZE,
            },
            timeout=REQUEST_TIMEOUT,
        )
        response.raise_for_status()
        payload = response.json()

        for order in payload.get("orders", []):
            yield order

        next_page = payload.get("next_page")


def output_path():
    load_date = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    return OUTPUT_ROOT / f"load_date={load_date}" / "orders.jsonl"


def write_orders(orders, destination):
    destination.parent.mkdir(parents=True, exist_ok=True)
    temp_path = destination.with_suffix(".tmp")

    with temp_path.open("w", encoding="utf-8") as file_handle:
        for order in orders:
            file_handle.write(json.dumps(order) + "\n")

    temp_path.replace(destination)


def main():
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    updated_after = (datetime.now(timezone.utc) - timedelta(days=WINDOW_DAYS)).isoformat()
    session = build_session()
    orders = list(fetch_orders(session, updated_after))
    destination = output_path()
    write_orders(orders, destination)
    logging.info("saved %s orders to %s", len(orders), destination)


if __name__ == "__main__":
    main()
