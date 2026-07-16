#!/bin/bash
set -e

# Ensure data directory exists
mkdir -p /app/pb_data

# Restore database from cloud backup if local DB doesn't exist
if [ ! -f /app/pb_data/data.db ]; then
    echo "Restoring database from IDrive e2 backup..."
    /app/litestream restore -config /app/litestream.yml -if-db-not-exists -o /app/pb_data/data.db
fi

# Start Litestream replication in the background
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

# Start PocketBase on the port Render provides (default 8090)
exec /app/pocketbase serve --http=0.0.0.0:${PORT:-8090}
