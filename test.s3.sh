#!/usr/bin/env bash
if [ "$#" -lt 5 ]; then
  cat >&2 <<'EOF'
Example:
  delete R2 bucket /BUCKET/*
  docker run --net host redis:8.8.0

  ./test.s3.sh \
    custom-jfs:latest
    https://ACCOUNT_ID.r2.cloudflarestorage.com \
    my-existing-r2-bucket \
    ACCESS_KEY_ID \
    SECRET_ACCESS_KEY \
    redis://localhost:6379

Then, check your R2 bucket panel manually.
EOF
  exit
fi

IMAGE=$1
ENDPOINT=${2%/}
BUCKET=$3
ACCESS_KEY_ID=$4
SECRET_ACCESS_KEY=$5
REDIS_ROOT=${6%/}

format() {
  local meta_db=$1
  local mount_point=$2
  docker run --rm \
    --network host \
    "$IMAGE" format \
    --storage s3 \
    --bucket "$ENDPOINT/$BUCKET" \
    --access-key "$ACCESS_KEY_ID" \
    --secret-key "$SECRET_ACCESS_KEY" \
    "$meta_db" \
    "$mount_point"
}

mount_and_write() {
  local name=$1
  local redis=$2
  local extra_flag=$3
  docker run -d \
    --name "$name" \
    --privileged \
    --network host \
    "$IMAGE" mount \
    --backup-meta=0 \
    --cache-dir=/cache \
    --cache-size=1024 \
    $extra_flag \
    "$redis" \
    /mnt
  sleep 3
  docker cp ./pkg "$name":/tmp/
  docker exec "$name" cp -a /tmp/pkg /mnt/
  docker exec "$name" sh -c 'sync && find /mnt && find /cache'
  docker rm -f "$name"
}

set -ex

format "$REDIS_ROOT/10" jfs-normal
mount_and_write jfs-normal "$REDIS_ROOT/10" ""

format "$REDIS_ROOT/11" jfs-noupload
mount_and_write jfs-noupload "$REDIS_ROOT/11" "--no-upload"
