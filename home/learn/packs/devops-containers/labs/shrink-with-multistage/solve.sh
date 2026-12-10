#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > Dockerfile <<'D'
FROM golang:1.24-alpine AS build
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 go build -o /out/server .

FROM alpine:3.21
COPY --from=build /out/server /usr/local/bin/server
USER nobody
EXPOSE 8080
CMD ["server"]
D
