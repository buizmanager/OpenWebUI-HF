FROM ghcr.io/open-webui/open-webui:main

# Install dependencies
RUN apt update && apt install -y \
    gcc \
    curl \
    sudo \
    git-lfs \
    openssl \
    && rm -rf /var/lib/apt/lists/*

# Install Python packages
RUN pip install --no-cache-dir \
    huggingface_hub \
    datasets

# Create necessary directories with proper permissions
RUN mkdir -p /app/data /app/hf_cache /tmp/hf_cache && \
    chmod -R 777 /app/data /app/hf_cache /tmp/hf_cache

# Set HuggingFace cache directory to writable location
ENV HF_HOME=/tmp/hf_cache
ENV HUGGINGFACE_HUB_CACHE=/tmp/hf_cache

# Copy sync scripts
COPY sync_storage.py /app/sync_storage.py
COPY start_with_sync.sh /start.sh

# Make scripts executable
RUN chmod +x /app/sync_storage.py /start.sh

# Set working directory
WORKDIR /app

# Expose port
EXPOSE 8080

# Start with sync
ENTRYPOINT ["/start.sh"]
