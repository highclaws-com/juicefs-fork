FROM golang:1.25-bookworm AS builder

WORKDIR /src
COPY . .

RUN go build -ldflags="-s -w" -o /out/juicefs .

FROM debian:bullseye-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates fuse3 && \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /out/juicefs /usr/bin/juicefs

RUN ln -s /usr/bin/juicefs /bin/mount.juicefs && \
    /usr/bin/juicefs --version

ENTRYPOINT ["/usr/bin/juicefs"]
