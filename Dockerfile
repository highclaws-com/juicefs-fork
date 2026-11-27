FROM golang:1.25.14-trixie AS builder

WORKDIR /src
COPY . .

RUN go build -ldflags="-s -w" -o /out/juicefs .

FROM debian:trixie-20261020-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        e2fsprogs \
        fuse3 \
        redis-tools \
        wget && \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /out/juicefs /usr/bin/juicefs

RUN ln -s /usr/bin/juicefs /bin/mount.juicefs && \
    /usr/bin/juicefs --version

ENTRYPOINT ["/usr/bin/juicefs"]
