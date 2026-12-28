# syntax=docker/dockerfile:1

# Multi-stage build for the ru-marketplace-mcp connectors.
#
# Stage 1 installs the workspace with uv into a self-contained virtualenv.
# Stage 2 is a plain Python runtime that copies only that virtualenv plus the
# source — uv itself never ships in the runtime image, keeping it lean and
# reducing the attack surface. This is the layout uv's own Docker guide
# recommends.
#
# Tags are pinned deliberately, each with its digest. The builder pins a uv
# release on Python 3.12; the runtime pins the same Python minor. Floating tags
# would let a base rebuild change the toolchain out from under a reproducible
# install. Dependabot (.github/dependabot.yml) moves the tags and digests.

# ---- Stage 1: build the environment -----------------------------------------
FROM ghcr.io/astral-sh/uv:0.14.0-python3.12-trixie-slim@sha256:fd279291e8bc9a27f105c097ecb4827625ef874b142a214bad13304dbeaaab91 AS builder

# - bytecode compile for faster cold starts (production images start often).
# - copy mode, not hardlink: the cache mount and the image are different
#   filesystems, so hardlinks would warn and fall back anyway.
# - install into the project's own .venv at /app/.venv.
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PROJECT_ENVIRONMENT=/app/.venv \
    UV_PYTHON_DOWNLOADS=0

WORKDIR /app

# First install ONLY dependencies, keyed on the manifests and lockfile. This
# layer is cached and reused across source edits, so day-to-day rebuilds skip
# re-downloading the dependency set. --frozen means "use uv.lock exactly, never
# re-resolve"; --no-install-project defers the workspace packages themselves to
# the next step; --no-dev drops the test/lint toolchain from the runtime image.
#
# Every one of the 54 workspace members must be listed here. `uv sync
# --all-packages` reads each member's pyproject.toml even under
# --no-install-project (it still resolves their workspace deps), so a missing
# manifest fails the resolve with "Distribution not found at:
# file:///app/packages/<member>". A `COPY packages/*/pyproject.toml ...` glob
# does NOT work: a multi-file COPY flattens every match into one destination
# path, collapsing the packages/<member>/ nesting the file:// sources require.
# So the members are enumerated explicitly, one COPY each.
COPY pyproject.toml uv.lock ./
COPY packages/mcp-core/pyproject.toml packages/mcp-core/pyproject.toml
COPY packages/wb-connector/pyproject.toml packages/wb-connector/pyproject.toml
COPY packages/ozon-connector/pyproject.toml packages/ozon-connector/pyproject.toml
COPY packages/yandex-connector/pyproject.toml packages/yandex-connector/pyproject.toml
COPY packages/detmir-connector/pyproject.toml packages/detmir-connector/pyproject.toml
COPY packages/compare-connector/pyproject.toml packages/compare-connector/pyproject.toml
COPY packages/avito-connector/pyproject.toml packages/avito-connector/pyproject.toml
COPY packages/taobao-connector/pyproject.toml packages/taobao-connector/pyproject.toml
COPY packages/megamarket-connector/pyproject.toml packages/megamarket-connector/pyproject.toml
COPY packages/lamoda-connector/pyproject.toml packages/lamoda-connector/pyproject.toml
COPY packages/dns-connector/pyproject.toml packages/dns-connector/pyproject.toml
COPY packages/citilink-connector/pyproject.toml packages/citilink-connector/pyproject.toml
COPY packages/aliexpress-connector/pyproject.toml packages/aliexpress-connector/pyproject.toml
COPY packages/cian-connector/pyproject.toml packages/cian-connector/pyproject.toml
COPY packages/regard-connector/pyproject.toml packages/regard-connector/pyproject.toml
COPY packages/compday-connector/pyproject.toml packages/compday-connector/pyproject.toml
COPY packages/bit28-connector/pyproject.toml packages/bit28-connector/pyproject.toml
COPY packages/mvideo-connector/pyproject.toml packages/mvideo-connector/pyproject.toml
COPY packages/eldorado-connector/pyproject.toml packages/eldorado-connector/pyproject.toml
COPY packages/priceru-connector/pyproject.toml packages/priceru-connector/pyproject.toml
COPY packages/youla-connector/pyproject.toml packages/youla-connector/pyproject.toml
COPY packages/kns-connector/pyproject.toml packages/kns-connector/pyproject.toml
COPY packages/nix-connector/pyproject.toml packages/nix-connector/pyproject.toml
COPY packages/onlinetrade-connector/pyproject.toml packages/onlinetrade-connector/pyproject.toml
COPY packages/vkusvill-connector/pyproject.toml packages/vkusvill-connector/pyproject.toml
COPY packages/globus-connector/pyproject.toml packages/globus-connector/pyproject.toml
COPY packages/magnit-connector/pyproject.toml packages/magnit-connector/pyproject.toml
COPY packages/lenta-connector/pyproject.toml packages/lenta-connector/pyproject.toml
COPY packages/auchan-connector/pyproject.toml packages/auchan-connector/pyproject.toml
COPY packages/metro-connector/pyproject.toml packages/metro-connector/pyproject.toml
COPY packages/pyaterochka-connector/pyproject.toml packages/pyaterochka-connector/pyproject.toml
COPY packages/perekrestok-connector/pyproject.toml packages/perekrestok-connector/pyproject.toml
COPY packages/av-connector/pyproject.toml packages/av-connector/pyproject.toml
COPY packages/dixy-connector/pyproject.toml packages/dixy-connector/pyproject.toml
COPY packages/lavka-connector/pyproject.toml packages/lavka-connector/pyproject.toml
COPY packages/yandex-eda-connector/pyproject.toml packages/yandex-eda-connector/pyproject.toml
COPY packages/uteka-connector/pyproject.toml packages/uteka-connector/pyproject.toml
COPY packages/zdravcity-connector/pyproject.toml packages/zdravcity-connector/pyproject.toml
COPY packages/eapteka-connector/pyproject.toml packages/eapteka-connector/pyproject.toml
COPY packages/apteka-connector/pyproject.toml packages/apteka-connector/pyproject.toml
COPY packages/chitaigorod-connector/pyproject.toml packages/chitaigorod-connector/pyproject.toml
COPY packages/petrovich-connector/pyproject.toml packages/petrovich-connector/pyproject.toml
COPY packages/vseinstrumenti-connector/pyproject.toml packages/vseinstrumenti-connector/pyproject.toml
COPY packages/goldapple-connector/pyproject.toml packages/goldapple-connector/pyproject.toml
COPY packages/domlenta-connector/pyproject.toml packages/domlenta-connector/pyproject.toml
COPY packages/baucenter-connector/pyproject.toml packages/baucenter-connector/pyproject.toml
COPY packages/maxidom-connector/pyproject.toml packages/maxidom-connector/pyproject.toml
COPY packages/lemanapro-connector/pyproject.toml packages/lemanapro-connector/pyproject.toml
COPY packages/plati-connector/pyproject.toml packages/plati-connector/pyproject.toml
COPY packages/ggsel-connector/pyproject.toml packages/ggsel-connector/pyproject.toml
COPY packages/wmcentre-connector/pyproject.toml packages/wmcentre-connector/pyproject.toml
COPY packages/funpay-connector/pyproject.toml packages/funpay-connector/pyproject.toml
COPY packages/playerok-connector/pyproject.toml packages/playerok-connector/pyproject.toml
COPY packages/marketplace-connector/pyproject.toml packages/marketplace-connector/pyproject.toml
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --all-packages --frozen --no-dev --no-install-project

# Now copy the source and install the workspace packages themselves. Only this
# thin layer rebuilds when application code changes.
COPY packages/ packages/
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --all-packages --frozen --no-dev

# ---- Stage 2: runtime -------------------------------------------------------
FROM python:3.12-slim-trixie@sha256:5b5fe805d367f8f5a359ded6ab2652b7f9a206453ee6ee789c0045ba6ec15016 AS runtime

# Playwright's bundled Node driver needs libatomic even with a remote browser.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libatomic1 \
        chromium \
        chromium-sandbox \
        xvfb \
        xauth \
        fonts-liberation \
        fonts-noto-color-emoji \
    && rm -rf /var/lib/apt/lists/*

# The connectors' CDP tier expects an operator-owned Chrome. In a detached
# Render container there is no desktop session, so provide a real Chromium
# process with a private virtual display rather than a headless browser.
# CDP remains bound to 127.0.0.1 by chrome_cdp.py; it is never exposed publicly.
RUN printf '%s\n' \
    '#!/bin/sh' \
    'exec xvfb-run -a -s "-screen 0 1365x768x24 -nolisten tcp" /usr/bin/chromium --no-sandbox --disable-dev-shm-usage "$@"' \
    > /usr/local/bin/chrome-cdp-wrapper \
    && chmod 0755 /usr/local/bin/chrome-cdp-wrapper

# Run as an unprivileged user: a scraper reachable over HTTP should not be root
# inside its container. Create the user first so the copied tree is owned by it.
RUN groupadd --system app && useradd --system --gid app --create-home --home-dir /home/app app

WORKDIR /app

# Copy the built virtualenv and the source it points at. The .venv is
# relocatable here because UV_PROJECT_ENVIRONMENT put it at the same /app/.venv
# path in the builder. Ownership is handed to the non-root user.
COPY --from=builder --chown=app:app /app/.venv /app/.venv
COPY --from=builder --chown=app:app /app/packages /app/packages

# The skills travel with the servers. Each connector has one, and it is how an
# agent learns the tool exists, when to reach for it, and which of its answers
# need a second look. A container with the servers but not the skills runs
# 53 MCP endpoints nothing knows how to use.
COPY --chown=app:app skills/ /app/skills/

# Put the venv on PATH so the console scripts (wb-mcp, ozon-mcp, ...) resolve
# directly, and keep Python from writing .pyc files or buffering stdout/stderr.
ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    CHROME_BINARY=/usr/local/bin/chrome-cdp-wrapper \
    CHROME_HEADLESS=0 \
    WB_TRANSPORT=dom

# HTTP transport is the only mode that makes sense in a detached container:
# stdio needs a client attached to this process's stdin/stdout, which nothing
# is. Bind to 0.0.0.0 so the port is reachable from OUTSIDE the container —
# the container boundary plus a locked-down published port is the perimeter
# here, NOT the in-process bind host. Publish this to 127.0.0.1 on the host
# (see docker-compose.yml). Pass MCP_HTTP_AUTH_TOKEN and MCP_HTTP_TENANT_ID at
# launch; both are required for this bind. Use a TLS reverse proxy for remote
# access. Each process and browser profile belongs to one tenant.
ENV MCP_TRANSPORT=http \
    MCP_HTTP_HOST=0.0.0.0 \
    MCP_HTTP_PORT=8000 \
    MCP_HTTP_PATH=/mcp

USER app

RUN python -c 'from playwright.sync_api import sync_playwright; sync_playwright().start().stop()'
RUN python - <<'PY'
import json
import os
import signal
import subprocess
import tempfile
import time
import urllib.request

profile = tempfile.mkdtemp(prefix="censorshop-cdp-smoke-")
command = [
    os.environ["CHROME_BINARY"],
    "--remote-debugging-port=9222",
    "--remote-debugging-address=127.0.0.1",
    f"--user-data-dir={profile}",
    "--no-first-run",
    "--no-default-browser-check",
    "about:blank",
]
proc = subprocess.Popen(
    command,
    start_new_session=True,
    stdout=subprocess.DEVNULL,
    stderr=subprocess.PIPE,
)
try:
    deadline = time.monotonic() + 12
    ready = False
    while time.monotonic() < deadline:
        if proc.poll() is not None:
            break
        try:
            with urllib.request.urlopen("http://127.0.0.1:9222/json/version", timeout=0.5) as response:
                ready = response.status == 200 and isinstance(json.load(response), dict)
            if ready:
                break
        except Exception:
            time.sleep(0.2)
    if not ready:
        if proc.poll() is None:
            os.killpg(proc.pid, signal.SIGTERM)
        try:
            _, stderr = proc.communicate(timeout=3)
        except subprocess.TimeoutExpired:
            os.killpg(proc.pid, signal.SIGKILL)
            _, stderr = proc.communicate(timeout=3)
        detail = stderr.decode("utf-8", "replace")[-3000:]
        raise SystemExit(f"Chromium CDP smoke test failed; exit={proc.returncode}; stderr={detail}")
    print("Chromium CDP smoke test passed")
finally:
    if proc.poll() is None:
        os.killpg(proc.pid, signal.SIGTERM)
        try:
            proc.wait(timeout=3)
        except subprocess.TimeoutExpired:
            os.killpg(proc.pid, signal.SIGKILL)
            proc.wait(timeout=3)
PY

EXPOSE 8000

# No HEALTHCHECK on purpose. These servers expose only the FastMCP JSON-RPC
# endpoint at $MCP_HTTP_PATH (/mcp); there is no plain-GET liveness route in the
# codebase (mcp_core/http.py is httpx timeout/error helpers, and runtime.py hands
# the socket straight to FastMCP without registering a custom route). The /mcp
# endpoint speaks streamable-HTTP: a bare GET does not return a simple 200, so a
# naive `curl -f http://127.0.0.1:8000/mcp` would flap. A truthful healthcheck
# needs a real liveness route — add `@mcp.custom_route("/healthz", methods=["GET"])`
# in mcp-core returning 200, then a HEALTHCHECK hitting it — but that is a code
# change in packages/, out of scope here. Until then, no check beats a lying one.

# Default to the Wildberries server; override the command to run any of the
# other shipped entry points — ozon-mcp, yandex-mcp, detmir-mcp, compare-mcp,
# avito-mcp, taobao-mcp, megamarket-mcp, lamoda-mcp, dns-mcp, citilink-mcp,
# aliexpress-mcp, cian-mcp, regard-mcp, compday-mcp, bit28-mcp, mvideo-mcp,
# eldorado-mcp, priceru-mcp, youla-mcp, kns-mcp, nix-mcp, onlinetrade-mcp,
# decision-mcp, or the unified marketplace-mcp (all sources in one server).
# docker-compose.yml shows running several at once, each on its own published port.
CMD ["wb-mcp"]
