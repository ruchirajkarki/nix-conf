#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > compose.yaml <<C
services:
  web:
    build: ./app
    ports:
      - "127.0.0.1:$(cat PORT):8000"
    environment:
      REDIS_HOST: cache
    depends_on:
      cache:
        condition: service_healthy
  cache:
    image: redis:7-alpine
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 2s
      retries: 10
C
