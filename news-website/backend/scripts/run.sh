#!/bin/bash
set -e

mkdir -p /app/pb_data

# Start Litestream replication in the background
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

# Start PocketBase (fresh DB if none exists, no restore needed)
echo "Starting PocketBase..."
exec /app/pocketbase serve --http=0.0.0.0:${PORT:-8090}
