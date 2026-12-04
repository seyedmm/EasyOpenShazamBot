# AGENTS.md

Telegram music-recognition bot (fork of OpenShazamBot): aiogram 3 + SQLAlchemy 2 async + SQLite/Postgres. Single app. No tests, lint, typecheck, or CI — the only way to verify is running the bot with a real Telegram token (polling mode for local work). README.md is the user-facing doc; this file covers what it gets wrong or omits.

**Enforced rule: EVERY change must be committed to git.** Never leave work in an uncommitted working tree — commit changes with a descriptive message as soon as the change set is complete and verified.

## Setup & running

- **Python 3.10–3.13 required.** Verified: on Python 3.14, `pip install -r requirements.txt` fails — no cp314 wheels exist for `aiohttp<3.12` (aiogram pin), `pydantic-core==2.23.4` (via `shazamio==0.8.0`'s exact `pydantic==2.9.2` pin), `numpy==2.2.2`, or `shazamio-core==1.1.2`, and source builds fail (PyO3 max 3.13). On 3.13 all four resolve from wheels. (Even if that were fixed, SQLAlchemy 2.0.40 skips installing `greenlet` on 3.14 — its marker is `python_version < "3.14"` — and the async engine fails at runtime without it.)
- DB drivers are **not** in `requirements.txt`; install per your `DATABASE_URL`: `aiosqlite` (SQLite), `asyncpg` (Postgres), or `aiomysql` (MySQL). The committed `.env` has `DATABASE_URL` commented out — for a zero-setup local run set `DATABASE_URL=sqlite+aiosqlite:///database.db` (+ `pip install aiosqlite`). The Docker image installs all three drivers.
- `aiohttp` is imported directly in `main.py` (webhook) and is pinned in `requirements.txt` — keep it within aiogram's allowed range (`<3.12,>=3.9.0`).
- `shazamio` must stay at 0.8.0: the code uses its 0.x raw-dict API (`recognize()` → `matches`/`track` keys); shazamio 1.x has a different API. It also pins `pydantic==2.9.2`, `numpy==2.2.2`, `anyio==4.3.0` exactly and ships the Rust extension `shazamio-core` (may need a Rust toolchain on platforms without wheels).
- System binaries: `ffmpeg` (audio extract/transcode) and `aria2c` (yt-dlp `external_downloader` in `app/services/song_process.py:40`) — both are in the README install section.
- `yt-dlp` is date-pinned (correct practice — YouTube extractors break often); keep that pin fresh or song downloads degrade.
- **Always run from the repo root.** `app/config.py` reads `app/data/default_texts.json` CWD-relative at import, and the app writes `songs/`, `user_files/`, `app.log`, and `test.json` into the CWD.
- All outbound HTTP honors the `http_proxy`/`https_proxy`/`no_proxy` env vars: `app/utils/proxy.py` resolves them for aiogram (via `aiohttp-socks`), shazamio, and yt-dlp/aria2c; httpx (song.link covers) and requests (ytmusicapi) honor them natively.
- Run: `python main.py -p` (polling, local dev) or `python main.py -w --port 8000` (webhook; production-only, needs public HTTPS + reverse proxy).
- Tables are auto-created at startup by `Base.metadata.create_all` in `main.py`. There is **no alembic/migrations** — schema changes require dropping/recreating the DB or manual SQL.
- Webhook mode reads `WEBHOOK_URL` / `WEBHOOK_PATH` from env vars (`app/config.py` defaults them to `""`); an empty `WEBHOOK_PATH` breaks aiohttp route registration. The webhook secret is `SECRET` from `.env`.

## Docker

- `Dockerfile`: `python:3.12-slim` + apt `ffmpeg`/`aria2` + all three async DB drivers (requirements.txt plus `aiosqlite asyncpg aiomysql`). Pre-creates `songs/` and `user_files/` (the app never creates `songs/` — see known issues). `.dockerignore` keeps `.env`, `.git`, `__pycache__`, and local runtime state out of the image.
- `docker-compose.yml`: `bot` (polling, default), `bot-webhook` (profile `webhook`, exposes 8000), `db` (Postgres 16, `pg_isready` healthcheck, `pgdata` volume). The bot services pass `env_file: .env` and default `DATABASE_URL` to the bundled `db` service; set `DATABASE_URL` in `.env` to override. `WEBHOOK_URL` is required for the webhook profile (compose fails fast with `:?`).
- Compose interpolates from `.env` and the shell env; `TOKEN`/`SECRET` must be filled in or the bot fails at `get_me()`.

## Configuration & credentials

- `DATABASE_URL`, `SECRET`, `TOKEN`, `WEBHOOK_URL`, `WEBHOOK_PATH`, and `ADMIN` come from env vars (python-dotenv reads `.env`; real env vars win). Everything else — size limits, `IS_GENERIC_URL_OK` — is hardcoded in `app/config.py`; edit it there, not env.
- `.env` is **git-tracked** (there is no `.gitignore` in this repo) but **excluded from the Docker image** via `.dockerignore` — compose passes it to the container at runtime. Never commit a real bot token or webhook secret into it.

## Architecture

- Entrypoint `main.py` → singletons in `app/core/bot.py` (bot) and `app/core/dispatcher.py` (dispatcher). Update middlewares inject into every handler's kwargs: `db` (per-update SQLAlchemy session), `bot_data` (i18n texts + bot info), and `user`/`chat` (DB rows, auto-created on first contact).
- Router registration order in `app/handlers/__init__.py` (start → group_admin → admin → music → callbacks → inline) is dispatch priority — first matching filter wins; keep it stable when adding routers.
- Handlers are thin; the real logic lives in `app/utils/helpers.py` (`HandlersHelper` — search/media/download/lyrics flows) and `app/services/song_process.py` (`Song` — ytmusicapi/shazamio, `YtDownload` — yt-dlp).
- All user-facing strings live in `app/data/default_texts.json` (top-level keys = language codes, ~20 languages), accessed as `bot_data.texts.<key>`. Don't hardcode new strings; add the key to every language (a missing key renders as `[key not found]`).
- `Music` rows are keyed by YouTube videoId: search = ytmusicapi, audio recognition = shazamio, streaming-platform links = song.link scrape → ytmusicapi.
- FSM uses a custom DB-backed storage (`app/utils/state.py`, named "PostgresStorage" but works with any async DB URL).

## Known issues (verified against current code)

- `DOWNLOAD_*_SIZE_IN_MG` typo: `app/utils/helpers.py:306,308` and `app/services/song_process.py:68,78` reference attributes that don't exist — `app/config.py` defines `DOWNLOAD_*_SIZE_IN_MB`. Any voice/video message or generic-URL download path crashes with `AttributeError`.
- `config.LOADING_SONG` (`app/config.py:27`) is a signed filebin URL with 60s expiry dated 2025-03-28 — long expired. Download / inline "loading" audio (`helpers.download_song`, chosen-inline-result flow) fails until replaced.
- `Song.search` (`app/services/song_process.py:152`) writes a debug `test.json` dump to the CWD on every search.
- `songs/` directory is never created (only `user_files/` gets `makedirs`) — first `YtDownload` write fails with `FileNotFoundError`.
- `app/filters.py:1` imports `BaseFilter` from `tracemalloc`, not `aiogram.filters`. Works today only because aiogram invokes filters as plain callables — a trap when adding filters.
- `PostgresStorage.set_state` (`app/utils/state.py:17`) does `state.state if state else None` — only works because every current caller passes a `State` object; passing a state-name string crashes it.
- Module-level `client = httpx.AsyncClient(http2=True, timeout=1)` in `app/utils/helpers.py:26` is dead code — don't reuse it (1s timeout, never closed).
