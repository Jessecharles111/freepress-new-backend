#!/bin/bash
set -e

mkdir -p /app/pb_data

# If no local database, try restoring from IDrive e2 using direct S3 URL
if [ ! -f /app/pb_data/data.db ]; then
    echo "No local DB found. Restoring from backup..."

    # Export the same credentials Litestream used for replication
    export AWS_ACCESS_KEY_ID="$LITESTREAM_ACCESS_KEY_ID"
    export AWS_SECRET_ACCESS_KEY="$LITESTREAM_SECRET_ACCESS_KEY"

    # Restore with a full S3 URL that includes the endpoint and forces path-style
    if /app/litestream restore \
        -o /app/pb_data/data.db \
        "s3://${LITESTREAM_S3_BUCKET}/news-db?endpoint=${LITESTREAM_S3_ENDPOINT}&force-path-style=true&region=us-midwest-1"; then
        echo "Restore successful!"
    else
        echo "Restore failed. Starting fresh."
        # If even this fails (e.g., empty bucket), start fresh but don't crash
    fi
else
    echo "Local database already exists, skipping restore."
fi

# Start Litestream replication (using litestream.yml + env vars)
echo "Starting Litestream replication..."
/app/litestream replicate -config /app/litestream.yml &
sleep 1

# Start PocketBase
exec /app/pocketbase serve --http=0.0.0.0:${PORT:-8090}
