# Python 3.10-3.13 only: the pinned deps (shazamio 0.8.0 -> pydantic 2.9.2, aiogram -> aiohttp <3.12)
# have no Python 3.14 wheels and fail to build from source. See requirements.txt.
# Images are pulled from the hub.hamdocker.ir Docker Hub mirror (official images live under library/)
FROM hub.hamdocker.ir/library/python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# System binaries:
#   ffmpeg - audio extraction/transcoding
#   aria2  - aria2c, the yt-dlp external downloader for song files
RUN apt-get update \
    && apt-get install -y --no-install-recommends ffmpeg aria2 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Python deps first for layer caching.
# DB drivers are intentionally NOT in requirements.txt - install all three async
# drivers so any DATABASE_URL (sqlite/postgres/mysql) works out of the box.
COPY requirements.txt .
RUN pip install -r requirements.txt aiosqlite asyncpg aiomysql

COPY . .

# The app writes these to its CWD and never creates songs/ itself.
RUN mkdir -p songs user_files

# Default: polling mode. Webhook mode: docker compose --profile webhook up
CMD ["python", "main.py", "-p"]
