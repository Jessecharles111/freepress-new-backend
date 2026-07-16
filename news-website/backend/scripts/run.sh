#!/bin/bash
set -e

mkdir -p /app/pb_data

# Attempt to restore database from IDrive e2 backup if local DB doesn't exist
if [ ! -f /app/pb_data/data.db ]; then
    echo "No local DB found. Trying to restore from backup..."
    # Restore using the config file (env vars are set by Render)
    if /app/litestream restore -config /app/litestream.yml -o /app/pb_data/data.db; then
        echo "Restore successful!"
    else
        echo "Restore failed or bucket empty. Starting fresh."
        # If restore fails, still start fresh but don't crash the whole process
    fi
else
    echo "Local database already exists, skipping restore."
fi

# Start Litestream replication in the background
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

# Start PocketBase
exec /app/pocketbase serve --http=0.0.0.0:${PORT:-8090}
