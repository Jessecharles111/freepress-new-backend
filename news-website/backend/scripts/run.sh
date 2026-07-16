#!/bin/bash
set -e

mkdir -p /app/pb_data

if [ ! -f /app/pb_data/data.db ]; then
    echo "No local DB. Restoring with full S3 URL..."
    # Build the exact S3 URL that Litestream will understand
    RESTORE_URL="s3://${LITESTREAM_S3_BUCKET}/news-db?endpoint=${LITESTREAM_S3_ENDPOINT}&force-path-style=true&region=us-midwest-1&access-key-id=${LITESTREAM_ACCESS_KEY_ID}&secret-access-key=${LITESTREAM_SECRET_ACCESS_KEY}"

    # Restore without config
    if /app/litestream restore -o /app/pb_data/data.db "$RESTORE_URL"; then
        echo "Restore successful!"
    else
        echo "Restore failed. Starting fresh."
    fi
else
    echo "Local DB exists, skipping restore."
fi

# Start PocketBase first
echo "Starting PocketBase..."
/app/pocketbase serve --http=0.0.0.0:${PORT:-8090} &
PB_PID=$!
sleep 2

# Start Litestream replication (with config, as before)
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

wait $PB_PID
