FROM node:22-bookworm-slim

# Install build tools for native dependencies (better-sqlite3) and Python runtime if local whisper script is present
RUN apt-get update \
  && apt-get install -y --no-install-recommends python3 make g++ \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install dependencies first for layer caching
COPY package.json package-lock.json* ./
RUN npm ci || npm install

# Copy application source and static assets
COPY tsconfig.json server.ts db.ts index.html login.html vaani.png ./
COPY css ./css
COPY js ./js
COPY backend ./backend
COPY audio ./audio

# Build production bundle (dist/server.js)
RUN npm run build

ENV NODE_ENV=production
ENV PORT=8080

EXPOSE 8080

CMD ["npm", "start"]
