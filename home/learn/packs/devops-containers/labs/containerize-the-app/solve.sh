#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > Dockerfile <<'D'
FROM python:3.13-alpine
WORKDIR /app
COPY app.py .
RUN adduser -D app
USER app
EXPOSE 8000
CMD ["python", "app.py"]
D
