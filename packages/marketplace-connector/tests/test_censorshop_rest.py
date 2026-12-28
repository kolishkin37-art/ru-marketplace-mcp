"""Focused offline tests for the CensorShop REST adapter."""

from __future__ import annotations

import asyncio
import json
import json
from types import SimpleNamespace

import pytest

from marketplace_connector import server


class _Request:
    def __init__(self, payload, *, host: str = "192.0.2.10", content_length: str | None = None):
        self._payload = payload
        self.client = SimpleNamespace(host=host)
        self.headers = {} if content_length is None else {"content-length": content_length}

    async def stream(self):
        if isinstance(self._payload, Exception):
            raise self._payload
        yield json.dumps(self._payload).encode("utf-8")


@pytest.fixture(autouse=True)
def _reset_search_limits():
    server._SEARCH_RATE_EVENTS.clear()
    yield
    server._SEARCH_RATE_EVENTS.clear()


@pytest.mark.parametrize(
    ("payload", "status"),
    [
        (None, 400),
        ([], 400),
        ({}, 400),
        ({"q": "x", "marketplace": "ozon"}, 400),
        ({"q": "phone", "marketplace": "unknown"}, 400),
        ({"q": "phone", "marketplace": []}, 400),
        ({"q": "phone", "marketplace": "ozon", "limit": True}, 400),
        ({"q": "phone", "marketplace": "ozon", "limit": 6}, 400),
    ],
)
def test_censorshop_search_rejects_invalid_payload(payload, status):
    response = asyncio.run(server.censorshop_search(_Request(payload)))
    assert response.status_code == status


def test_censorshop_search_rejects_oversized_body():
    request = _Request({"q": "phone", "marketplace": "ozon"}, content_length="20000")
    response = asyncio.run(server.censorshop_search(request))
    assert response.status_code == 413


def test_censorshop_search_rejects_oversized_body():
    request = _Request({"q": "phone", "marketplace": "ozon"}, content_length="20000")
    response = asyncio.run(server.censorshop_search(request))
    assert response.status_code == 413


def test_censorshop_search_rejects_invalid_json():
    response = asyncio.run(server.censorshop_search(_Request(ValueError("bad json"))))
    assert response.status_code == 400


def test_censorshop_search_maps_yandex_and_returns_real_offer_fields(monkeypatch):
    calls = []

    class _Result:
        def model_dump(self, **kwargs):
            return {
                "offers": [
                    {
                        "title": "Phone",
                        "url": "https://market.example/item/1",
                        "seller": "Seller",
                        "price_rub": 12345,
                        "rating": 4.8,
                        "rating_count": 91,
                    },
                    {"title": "Bad URL", "url": "javascript:alert(1)"},
                ],
                "source_outcomes": [{"source": "yandex_market", "status": "ok"}],
                "complete": True,
                "warnings": [],
            }

    async def compare_prices(query, **kwargs):
        calls.append((query, kwargs))
        return _Result()

    monkeypatch.setitem(server._MOUNTED_MODULES, "compare", SimpleNamespace(compare_prices=compare_prices))
    response = asyncio.run(
        server.censorshop_search(_Request({"q": " phone ", "marketplace": "yandex", "limit": 3}))
    )

    assert response.status_code == 200
    assert calls == [
        (
            "phone",
            {
                "per_source_limit": 3,
                "sources": ["yandex_market"],
                "in_stock_only": False,
                "sort_by": "price",
            },
        )
    ]
    body = response.body.decode("utf-8")
    assert '"price_rub":12345' in body
    assert '"rating":4.8' in body
    assert '"rating_count":91' in body
    assert '"complete":true' in body
    assert "javascript:" not in body


def test_censorshop_search_returns_503_when_compare_module_is_missing(monkeypatch):
    monkeypatch.delitem(server._MOUNTED_MODULES, "compare", raising=False)
    response = asyncio.run(server.censorshop_search(_Request({"q": "phone", "marketplace": "ozon"})))
    assert response.status_code == 503


def test_censorshop_search_enforces_per_client_rate_limit(monkeypatch):
    monkeypatch.setattr(server, "_SEARCH_RATE_MAX", 1)
    monkeypatch.setitem(server._MOUNTED_MODULES, "compare", SimpleNamespace(compare_prices=None))
    payload = {"q": "phone", "marketplace": "ozon"}

    first = asyncio.run(server.censorshop_search(_Request(payload)))
    second = asyncio.run(server.censorshop_search(_Request(payload)))

    assert first.status_code == 503
    assert second.status_code == 429
