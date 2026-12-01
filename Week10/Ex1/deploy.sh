#!/usr/bin/env bash

set -euo pipefail

SHA="${1:?Missing commit SHA}"

IMAGE="ghcr.io/24021501-hunglk/hk1_2627_int3505e_1/flask-cicd"
NEW_IMAGE="${IMAGE}:${SHA}"

CONTAINER="flask-api"
BACKUP="flask-api-backup"
PORT=8000

echo "Deploying image: $NEW_IMAGE"

# Pull image mới
docker pull "$NEW_IMAGE"

# Kiểm tra backup còn sót lại
if docker container inspect "$BACKUP" >/dev/null 2>&1; then
    echo "Existing backup found. Check it before deploying."
    exit 1
fi

# Sao lưu container hiện tại
if docker container inspect "$CONTAINER" >/dev/null 2>&1; then
    docker stop "$CONTAINER"
    docker rename "$CONTAINER" "$BACKUP"
fi

# Hàm rollback
rollback() {
    echo "Deployment failed. Rolling back..."

    docker rm -f "$CONTAINER" 2>/dev/null || true

    if docker container inspect "$BACKUP" >/dev/null 2>&1; then
        docker rename "$BACKUP" "$CONTAINER"
        docker start "$CONTAINER"

        echo "Previous version restored."
    else
        echo "No previous version available."
    fi

    exit 1
}

# Khởi chạy container mới
docker run -d \
    --name "$CONTAINER" \
    --restart unless-stopped \
    -p "127.0.0.1:${PORT}:8000" \
    "$NEW_IMAGE" || rollback

# Kiểm tra readiness
echo "Checking readiness..."

for i in $(seq 1 15); do
    if curl -fsS --max-time 2 \
        "http://127.0.0.1:${PORT}/healthz"; then

        echo
        echo "Deployment successful."

        docker rm -f "$BACKUP" 2>/dev/null || true

        exit 0
    fi

    echo "Attempt $i/15 failed."
    sleep 2
done

# Rollback nếu readiness thất bại
rollback
