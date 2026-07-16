FROM alpine:3.20

# Install necessary packages (ca-certificates for HTTPS, bash for run.sh)
RUN apk add --no-cache bash ca-certificates

# Set working directory
WORKDIR /app

# Copy pre-downloaded binaries and configs
COPY pocketbase /app/pocketbase
COPY litestream /app/litestream
COPY scripts/run.sh /app/scripts/run.sh
COPY litestream.yml /app/litestream.yml

# Make binaries and script executable
RUN chmod +x /app/pocketbase /app/litestream /app/scripts/run.sh

# Expose port (Render will override with PORT env var)
EXPOSE 8090

# Start the service
CMD ["/app/scripts/run.sh"]
