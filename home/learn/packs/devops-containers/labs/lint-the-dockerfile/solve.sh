#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > Dockerfile <<'D'
FROM python:3.13-slim
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY app.py /app/app.py
RUN useradd --create-home app
USER app
CMD ["python", "app.py"]
D
