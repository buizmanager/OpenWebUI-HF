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

# Copy sync scripts
COPY sync_storage.py /app/sync_storage.py
COPY start_with_sync.sh /start.sh

# Make scripts executable
RUN chmod +x /app/sync_storage.py /start.sh

# Create data directory
RUN mkdir -p /app/data

# Set working directory
WORKDIR /app

# Expose port
EXPOSE 8080

# Start with sync
ENTRYPOINT ["/start.sh"]
