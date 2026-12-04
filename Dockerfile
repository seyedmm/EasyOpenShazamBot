# Python 3.10-3.13 only: the pinned deps (shazamio 0.8.0 -> pydantic 2.9.2, aiogram -> aiohttp <3.12)
# have no Python 3.14 wheels and fail to build from source. See requirements.txt.
#
# No apt in this image: ffmpeg is a pinned static build fetched from GitHub,
# so the build never downloads the Debian package index.
# Images are pulled from the hub.hamdocker.ir Docker Hub mirror (official images live under library/)
FROM hub.hamdocker.ir/library/python:3.12-slim

ARG TARGETARCH=amd64

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# Static ffmpeg binary (pinned release, GPL build = same codec coverage as distro packages),
# used by:
#   - song_process.Song.extract_audio_from_video (ffmpeg-python, video -> mp3 for recognition)
#   - yt-dlp's FFmpegExtractAudio postprocessor (link downloads -> m4a)
# If the asset is ever removed from the "latest" release tag, bump the version in both URLs.
# Extract with python's tarfile, not `tar xJf`: the slim image has no xz binary
# (it is purged after the build of the base image); python's lzma module and
# liblzma5 are present.
RUN case "${TARGETARCH}" in \
        amd64) url="https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases/download/latest/ffmpeg-n8.1-latest-linux64-gpl-8.1.tar.xz" ;; \
        arm64) url="https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases/download/latest/ffmpeg-n8.1-latest-linuxarm64-gpl-8.1.tar.xz" ;; \
        *) echo "unsupported TARGETARCH: ${TARGETARCH}" >&2 && exit 1 ;; \
    esac \
    && python -c "import sys, urllib.request; urllib.request.urlretrieve(sys.argv[1], sys.argv[2])" \
        "$url" /tmp/ffmpeg.tar.xz \
    && python -c "import tarfile; tarfile.open('/tmp/ffmpeg.tar.xz').extractall('/tmp', filter='data')" \
    && install -m755 /tmp/ffmpeg-*/bin/ffmpeg /usr/local/bin/ffmpeg \
    && rm -rf /tmp/ffmpeg.tar.xz /tmp/ffmpeg-*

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
