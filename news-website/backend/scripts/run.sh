#!/bin/bash
set -e

mkdir -p /app/pb_data

# If no local database, restore from the same config that replication uses
if [ ! -f /app/pb_data/data.db ]; then
    echo "No local DB found. Attempting restore from backup..."
    # Export standard AWS variables from your Render environment variables
    export AWS_ACCESS_KEY_ID="$LITESTREAM_ACCESS_KEY_ID"
    export AWS_SECRET_ACCESS_KEY="$LITESTREAM_SECRET_ACCESS_KEY"
    export AWS_ENDPOINT_URL_S3="https://${LITESTREAM_S3_ENDPOINT}"
    echo "Using access key starting with: ${AWS_ACCESS_KEY_ID:0:4}..."
    # Restore using the config file (which already proved it works with replication)
    if /app/litestream restore -config /app/litestream.yml -o /app/pb_data/data.db; then
        echo "Restore successful!"
    else
        echo "Restore failed – starting fresh."
    fi
else
    echo "Local database exists, skipping restore."
fi

# Start PocketBase FIRST to avoid database locks
echo "Starting PocketBase..."
/app/pocketbase serve --http=0.0.0.0:${PORT:-8090} &
PB_PID=$!
sleep 2  # Let PocketBase initialize and apply any migrations

# Start Litestream replication in the background
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

# Keep the container alive with PocketBase
wait $PB_PID
