#!/usr/bin/env python3
"""Локальная замена TheCatAPI для повторяемого прогона ошибок (docs/quality-gates.md).

  python tool/mock_cat_api.py --mode ok|empty|no_breed|slow|http500|bad_image|forbidden

Приложение смотрит на стенд через
  --dart-define=CAT_API_BASE_URL=http://127.0.0.1:8765/v1 --dart-define=CAT_API_KEY=test
(на эмуляторе Android - http://10.0.2.2:8765/v1).
"""

from __future__ import annotations

import argparse
import itertools
import json
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

CDN = "https://cdn2.thecatapi.com/images"
BREEDS = [
    {
        "id": "abys",
        "name": "Abyssinian",
        "description": "Active, energetic, independent, intelligent, gentle.",
        "origin": "Egypt",
        "temperament": "Active, Energetic, Independent, Intelligent, Gentle",
        "life_span": "14 - 15",
        "weight": {"metric": "3 - 5"},
        "alt_names": "",
        "affection_level": 5,
        "energy_level": 5,
        "intelligence": 5,
        "child_friendly": 3,
        "social_needs": 5,
        "vocalisation": 1,
        "image": {"url": f"{CDN}/0XYvRd7oD.jpg"},
        "photo": f"{CDN}/0XYvRd7oD.jpg",
    },
    {
        "id": "beng",
        "name": "Bengal",
        "description": "Bengals are a lot of fun to live with.",
        "origin": "United States",
        "temperament": "Alert, Agile, Energetic, Demanding, Intelligent",
        "life_span": "12 - 15",
        "weight": {"metric": "3 - 7"},
        "affection_level": 5,
        "energy_level": 5,
        "intelligence": 5,
        "child_friendly": 4,
        "social_needs": 5,
        "vocalisation": 5,
        "image": {"url": f"{CDN}/O3btzLlsO.png"},
        "photo": f"{CDN}/O3btzLlsO.png",
    },
    {
        "id": "sfol",
        "name": "Scottish Fold",
        "description": "The Scottish Fold is a sweet, charming breed.",
        "origin": "United Kingdom",
        "temperament": "Affectionate, Intelligent, Loyal, Playful, Social",
        "life_span": "11 - 14",
        "weight": {"metric": "2 - 5"},
        "image": {"url": f"{CDN}/e0d.jpg"},
        "photo": f"{CDN}/e0d.jpg",
    },
]
_counter = itertools.count()


def make_handler(mode: str):
    class Handler(BaseHTTPRequestHandler):
        def _send(self, code: int, payload) -> None:
            body = b"" if payload is None else json.dumps(payload).encode("utf-8")
            self.send_response(code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            self.wfile.write(body)

        def do_OPTIONS(self) -> None:
            self.send_response(204)
            self.send_header("Access-Control-Allow-Origin", "*")
            self.send_header("Access-Control-Allow-Headers", "*")
            self.send_header("Access-Control-Allow-Methods", "GET, OPTIONS")
            self.end_headers()

        def do_GET(self) -> None:
            path = self.path.split("?", 1)[0]
            if mode == "slow":
                time.sleep(12)
            if mode == "http500":
                return self._send(500, {"message": "boom"})
            if mode == "forbidden":
                return self._send(401, {"message": "invalid api key"})
            breeds = [{k: v for k, v in b.items() if k != "photo"} for b in BREEDS]
            if path.endswith("/images/search"):
                n = next(_counter)
                breed = BREEDS[n % len(BREEDS)]
                if mode == "empty":
                    return self._send(200, [])
                if mode == "no_breed":
                    return self._send(200, [{"id": f"x{n}", "url": breed["photo"], "breeds": []}])
                host = self.headers.get("Host", "127.0.0.1:8765")
                url = f"http://{host}/missing.jpg" if mode == "bad_image" else breed["photo"]
                return self._send(200, [{"id": f"cat{n}", "url": url, "breeds": [breeds[n % len(BREEDS)]]}])
            if path.endswith("/breeds"):
                return self._send(200, breeds)
            return self._send(404, {"message": "not found"})

    return Handler


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--mode",
        default="ok",
        choices=["ok", "empty", "no_breed", "slow", "http500", "bad_image", "forbidden"],
    )
    parser.add_argument("--port", type=int, default=8765)
    args = parser.parse_args()
    # Иначе на Windows второй экземпляр молча слушает тот же порт, а отвечает старый.
    ThreadingHTTPServer.allow_reuse_address = False
    server = ThreadingHTTPServer(("127.0.0.1", args.port), make_handler(args.mode))
    print(f"Mock Cat API on http://127.0.0.1:{args.port}/v1 mode={args.mode}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
