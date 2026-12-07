# Builder: compile Xray-core v26.11.9 from source with pion/dtls bumped to
# v3.1.14 (fixes CVE-2026-135388 / CVE-2026-135389, CRITICAL in v3.1.5).
FROM golang:1.27-alpine AS builder
RUN apk add --no-cache git
WORKDIR /src
RUN git clone --depth 1 --branch v26.11.9 https://github.com/XTLS/Xray-core.git .
RUN go get github.com/pion/dtls/v3@v3.1.14 \
 && CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o /xray ./main
# Runtime: minimal alpine + python mux
FROM alpine:3.22
RUN apk add --no-cache ca-certificates python3
COPY --from=builder /xray /usr/local/bin/xray
WORKDIR /app
COPY mux.py entrypoint.sh ./
CMD ["sh", "/app/entrypoint.sh"]
