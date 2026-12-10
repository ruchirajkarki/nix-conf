#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
mkdir work
echo "$LAB_PREFIX" > work/IMAGE
cat > work/main.go <<'G'
package main

import (
	"fmt"
	"net/http"
)

func main() {
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) { fmt.Fprintln(w, "hello from go") })
	http.ListenAndServe(":8080", nil)
}
G
printf 'module shop\n\ngo 1.24\n' > work/go.mod
cat > work/Dockerfile <<'D'
FROM golang:1.24-alpine
WORKDIR /src
COPY . .
RUN go build -o /usr/local/bin/server .
CMD ["server"]
D
