#!/bin/bash
set -e

mkdir -p /app/pb_data

if [ ! -f /app/pb_data/data.db ]; then
    echo "No local DB found. Restoring from backup..."

    # Export standard AWS variables (Litestream uses these)
    export AWS_ACCESS_KEY_ID="$LITESTREAM_ACCESS_KEY_ID"
    export AWS_SECRET_ACCESS_KEY="$LITESTREAM_SECRET_ACCESS_KEY"
    export AWS_ENDPOINT_URL_S3="https://${LITESTREAM_S3_ENDPOINT}"
    export AWS_REGION="us-midwest-1"

    echo "Access key starts with: ${AWS_ACCESS_KEY_ID:0:4}..."
    echo "Endpoint: $AWS_ENDPOINT_URL_S3"

    # Restore using a simple S3 URL (no query params) – Litestream will use the env vars
    if /app/litestream restore \
        -o /app/pb_data/data.db \
        "s3://${LITESTREAM_S3_BUCKET}/news-db"; then
        echo "Restore successful!"
    else
        echo "Restore failed. Starting fresh."
    fi
else
    echo "Local DB exists, skipping restore."
fi

# Start PocketBase first (so Litestream doesn't lock the DB)
echo "Starting PocketBase..."
/app/pocketbase serve --http=0.0.0.0:${PORT:-8090} &
PB_PID=$!
sleep 2

# Start Litestream replication (it will attach to the existing DB)
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

wait $PB_PID
