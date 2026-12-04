"""Resolve proxy URLs from the standard http_proxy/https_proxy environment variables."""
import os
from urllib.parse import urlparse


def _bypassed(host: str, no_proxy: str | None) -> bool:
    """Standard no_proxy semantics: '*' or exact/dot-suffix host match."""
    if not no_proxy:
        return False
    if no_proxy.strip() == "*":
        return True
    for entry in no_proxy.split(","):
        entry = entry.strip().lstrip(".").lstrip("*").lstrip(".").lower()
        if entry and (host == entry or host.endswith("." + entry)):
            return True
    return False


def get_proxy(url: str) -> str | None:
    """Return the proxy URL to use for *url*, or None for a direct connection.

    Reads http_proxy/https_proxy in any case (http_proxy, HTTPS_PROXY, ...)
    and honors no_proxy/NO_PROXY. Prefers the proxy matching the URL scheme,
    falling back to the other one. The returned URL is passed through as-is,
    so plain http and socks5:// proxies both work.
    """
    https_proxy = os.environ.get("https_proxy") or os.environ.get("HTTPS_PROXY")
    http_proxy = os.environ.get("http_proxy") or os.environ.get("HTTP_PROXY")
    if not (https_proxy or http_proxy):
        return None

    parsed = urlparse(url)
    host = (parsed.hostname or "").lower()
    if not host:
        return None

    if _bypassed(host, os.environ.get("no_proxy") or os.environ.get("NO_PROXY")):
        return None

    if parsed.scheme and parsed.scheme.lower() == "http":
        return http_proxy or https_proxy
    return https_proxy or http_proxy
