#!/bin/bash
set -e

mkdir -p /app/pb_data

if [ ! -f /app/pb_data/data.db ]; then
    echo "No local DB found. Restoring from replica 's3'..."
    export AWS_ACCESS_KEY_ID="$LITESTREAM_ACCESS_KEY_ID"
    export AWS_SECRET_ACCESS_KEY="$LITESTREAM_SECRET_ACCESS_KEY"

    # Use -config and -replica to point to the exact replica defined in litestream.yml
    if /app/litestream restore \
        -config /app/litestream.yml \
        -replica s3 \
        -o /app/pb_data/data.db; then
        echo "Restore successful!"
    else
        echo "Restore failed. Starting fresh."
    fi
else
    echo "Local DB exists, skipping restore."
fi

# Start PocketBase first to avoid database locks
echo "Starting PocketBase..."
/app/pocketbase serve --http=0.0.0.0:${PORT:-8090} &
PB_PID=$!
sleep 2

# Start Litestream replication (it will pick up from the restored DB)
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

wait $PB_PID
