#!/bin/bash
set -e

mkdir -p /app/pb_data

if [ ! -f /app/pb_data/data.db ]; then
    echo "No local DB. Restoring using config + explicit DB path..."
    # Export every variable the config needs
    export LITESTREAM_ACCESS_KEY_ID LITESTREAM_SECRET_ACCESS_KEY LITESTREAM_S3_ENDPOINT LITESTREAM_S3_BUCKET
    # Also export standard AWS vars (belt and suspenders)
    export AWS_ACCESS_KEY_ID="$LITESTREAM_ACCESS_KEY_ID"
    export AWS_SECRET_ACCESS_KEY="$LITESTREAM_SECRET_ACCESS_KEY"

    # Restore with config AND the database path as argument
    if /app/litestream restore -config /app/litestream.yml /app/pb_data/data.db; then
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

# Start replication
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

wait $PB_PID
