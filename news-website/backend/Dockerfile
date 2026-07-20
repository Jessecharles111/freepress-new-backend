FROM alpine:3.20

# Install bash, curl, and ca-certificates
RUN apk add --no-cache bash curl ca-certificates

WORKDIR /app

# Detect architecture and download the correct PocketBase binary
ARG TARGETARCH
RUN echo "Building for architecture: ${TARGETARCH}" \
 && if [ "${TARGETARCH}" = "arm64" ]; then \
        PB_ARCH="arm64"; \
        LITESTREAM_ARCH="arm64"; \
    else \
        PB_ARCH="amd64"; \
        LITESTREAM_ARCH="amd64"; \
    fi \
 && curl -L -o pocketbase.zip "https://github.com/pocketbase/pocketbase/releases/download/v0.22.0/pocketbase_0.22.0_linux_${PB_ARCH}.zip" \
 && unzip pocketbase.zip -d /app \
 && rm pocketbase.zip \
 && curl -L -o litestream.tar.gz "https://github.com/benbjohnson/litestream/releases/download/v0.3.13/litestream-v0.3.13-linux-${LITESTREAM_ARCH}.tar.gz" \
 && tar -xzf litestream.tar.gz -C /app \
 && rm litestream.tar.gz \
 && chmod +x /app/pocketbase /app/litestream

COPY scripts/run.sh /app/scripts/run.sh
COPY litestream.yml /app/litestream.yml

RUN chmod +x /app/scripts/run.sh

EXPOSE 8090

CMD ["/app/scripts/run.sh"]
