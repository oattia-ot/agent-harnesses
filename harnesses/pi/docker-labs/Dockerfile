FROM node:24-bookworm-slim

# Install essential tools required by Pi (bash, git, ripgrep, ca-certificates)
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       bash \
       ca-certificates \
       git \
       ripgrep \
       curl \
    && rm -rf /var/lib/apt/lists/*

# Install Pi coding agent globally
RUN npm install -g --ignore-scripts @earendil-works/pi-coding-agent

# The official node image already has a non-root 'node' user (UID 1000).
# Ensure the Pi agent home directory exists and is owned by that user.
RUN mkdir -p /home/node/.pi/agent \
    && chown -R node:node /home/node/.pi

# Set working directory
WORKDIR /workspace

# Switch to the existing non-root user
USER node

# Default entrypoint
ENTRYPOINT ["pi"]
