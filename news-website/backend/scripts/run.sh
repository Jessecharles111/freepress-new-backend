#!/bin/bash
set -e

mkdir -p /app/pb_data

if [ ! -f /app/pb_data/data.db ]; then
    echo "No local DB. Restoring from replica 's3' using config..."
    export AWS_ACCESS_KEY_ID="$LITESTREAM_ACCESS_KEY_ID"
    export AWS_SECRET_ACCESS_KEY="$LITESTREAM_SECRET_ACCESS_KEY"

    # No -o flag – the config already specifies the database path
    if /app/litestream restore -config /app/litestream.yml; then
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

# Then start replication
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

wait $PB_PID
