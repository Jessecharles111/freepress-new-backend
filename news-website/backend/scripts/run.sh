#!/bin/bash
set -e

# Ensure data directory exists
mkdir -p /app/pb_data

# Restore database from IDrive e2 using direct S3 URL (no config needed)
if [ ! -f /app/pb_data/data.db ]; then
    echo "Restoring database from IDrive e2 backup..."
    /app/litestream restore \
        -o /app/pb_data/data.db \
        "s3://${LITESTREAM_S3_BUCKET}/news-db"
fi

# Start Litestream replication in the background (uses litestream.yml)
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

# Start PocketBase on the port Render provides
exec /app/pocketbase serve --http=0.0.0.0:${PORT:-8090}
