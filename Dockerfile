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

# Set HuggingFace cache directory to tmp (usually writable)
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
