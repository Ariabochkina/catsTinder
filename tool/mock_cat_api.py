#!/usr/bin/env python3
"""Minimal TheCatAPI stand-in for repeating quality-gate failure modes.

Usage:
  python tool/mock_cat_api.py              # normal cat + breeds
  python tool/mock_cat_api.py --mode empty
  python tool/mock_cat_api.py --mode no_breed
  python tool/mock_cat_api.py --mode slow
  python tool/mock_cat_api.py --mode http500
  python tool/mock_cat_api.py --mode bad_image

Then run the app with:
  --dart-define=CAT_API_BASE_URL=http://127.0.0.1:8765/v1
  --dart-define=CAT_API_KEY=test
"""

from __future__ import annotations

import argparse
import json
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

BREED = {
    "id": "abys",
    "name": "Abyssinian",
    "description": "Active and curious.",
    "origin": "Egypt",
    "temperament": "Active, Energetic, Independent",
    "life_span": "14-15",
    "alt_names": "",
    "country_code": "EG",
}


def make_handler(mode: str):
    class Handler(BaseHTTPRequestHandler):
        def log_message(self, fmt: str, *args) -> None:
            print("%s - %s" % (self.address_string(), fmt % args))

        def _send(self, code: int, payload):
            body = json.dumps(payload).encode("utf-8") if payload is not None else b""
            self.send_response(code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            if body:
                self.wfile.write(body)

        def do_OPTIONS(self):
            self.send_response(204)
            self.send_header("Access-Control-Allow-Origin", "*")
            self.send_header("Access-Control-Allow-Headers", "*")
            self.send_header("Access-Control-Allow-Methods", "GET, OPTIONS")
            self.end_headers()

        def do_GET(self):
            path = self.path.split("?", 1)[0]
            if mode == "slow":
                time.sleep(12)
            if mode == "http500":
                self._send(500, {"message": "boom"})
                return
            if path.endswith("/images/search"):
                if mode == "empty":
                    self._send(200, [])
                    return
                if mode == "no_breed":
                    self._send(
                        200,
                        [{"id": "x", "url": "https://cdn2.thecatapi.com/images/0XYvRd7oD.jpg", "breeds": []}],
                    )
                    return
                url = (
                    "https://invalid.example.invalid/missing.jpg"
                    if mode == "bad_image"
                    else "https://cdn2.thecatapi.com/images/0XYvRd7oD.jpg"
                )
                self._send(200, [{"id": "demo", "url": url, "breeds": [BREED]}])
                return
            if path.endswith("/breeds"):
                self._send(200, [BREED])
                return
            self._send(404, {"message": "not found"})

    return Handler


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--mode",
        default="ok",
        choices=["ok", "empty", "no_breed", "slow", "http500", "bad_image"],
    )
    parser.add_argument("--port", type=int, default=8765)
    args = parser.parse_args()
    server = ThreadingHTTPServer(("127.0.0.1", args.port), make_handler(args.mode))
    print(f"Mock Cat API on http://127.0.0.1:{args.port}/v1 mode={args.mode}")
    server.serve_forever()


if __name__ == "__main__":
    main()
