FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY app ./app
COPY web ./web

# /config is where a mounted config.yaml lands (docker-compose does this).
# Hosting platforms have no such file; the app falls back to defaults plus
# WALLDISPLAY_* variables, so a missing file here is not an error.
#
# /data is the one path a hosting platform needs mounted: the database, the feed
# cache and the photos all live under it, because Railway allows one volume per
# service. Defaulting to it here rather than documenting two variables is
# deliberate -- the container filesystem is wiped on every deploy, so a forgotten
# WALLDISPLAY_DATA_DIR silently loses the photos and typed-in appointments on the
# next push. Mounting a volume at /data is now the whole of the persistence
# setup. docker-compose.yml points these back at /config/* for a local run.
ENV WALLDISPLAY_CONFIG=/config/config.yaml \
    WALLDISPLAY_DATA_DIR=/data \
    WALLDISPLAY_PHOTO_DIR=/data/photos \
    PYTHONUNBUFFERED=1

EXPOSE 8080

# Not `uvicorn --port 8080`: hosting platforms assign a port through $PORT, and
# hardcoding one means the healthcheck never passes. Going through the module's
# own entrypoint keeps that decision in config.py where the rest of it lives.
CMD ["python", "-m", "app.main"]
