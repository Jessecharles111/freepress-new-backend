#!/bin/bash
set -e

mkdir -p /app/pb_data

if [ ! -f /app/pb_data/data.db ]; then
    echo "Restoring database from IDrive e2 backup..."
    /app/litestream restore \
        -o /app/pb_data/data.db \
        "s3://${LITESTREAM_S3_BUCKET}/news-db?endpoint=${LITESTREAM_S3_ENDPOINT}&force-path-style=true"
fi

echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

exec /app/pocketbase serve --http=0.0.0.0:${PORT:-8090}
