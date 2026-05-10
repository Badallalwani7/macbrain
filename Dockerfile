FROM node:20-slim

# Install FFmpeg + Python + pip in one layer
RUN apt-get update && apt-get install -y \
    ffmpeg \
    python3 \
    python3-pip \
    python3-venv \
    libgomp1 \
    && rm -rf /var/lib/apt/lists/*

# Install rembg into a venv (avoids system package conflicts)
RUN python3 -m venv /opt/rembg-env && \
    /opt/rembg-env/bin/pip install --no-cache-dir rembg

# Make rembg available as a command
RUN ln -s /opt/rembg-env/bin/rembg /usr/local/bin/rembg

WORKDIR /app

# Install node deps
COPY package.json ./
RUN npm install --omit=dev

# Copy app
COPY . .

# Create required dirs
RUN mkdir -p public/results temp-requests uploads

EXPOSE 3001

ENV PORT=3001
ENV NODE_ENV=production

CMD ["node", "server.js"]
