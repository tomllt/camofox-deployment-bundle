# Stage 1: Build TypeScript
FROM node:22-slim AS builder
WORKDIR /app

COPY package*.json ./
RUN npm ci --ignore-scripts

COPY tsconfig.json ./
COPY src/ ./src/
COPY plugin.ts ./
COPY openclaw.plugin.json ./

RUN npm run build

# Stage 2: Production
FROM node:22-slim
WORKDIR /app

ARG YT_DLP_VERSION=2026.02.21
ARG CAMOUFOX_VERSION=150.0.2
ARG CAMOUFOX_RELEASE=alpha.25
ARG CAMOUFOX_LINUX_ARM64_URL=https://gh-proxy.com/https://github.com/daijro/camoufox/releases/download/v150.0.2-beta.25/camoufox-150.0.2-alpha.25-lin.arm64.zip

# Persistent data defaults (profiles/downloads/cookies live under /home/node/.camofox)
ENV CAMOFOX_PROFILES_DIR=/home/node/.camofox/profiles
ENV PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1

# Ensure persistent directories exist and are writable by the node user
RUN mkdir -p /home/node/.camofox/profiles /home/node/.camofox/downloads \
	&& chown -R node:node /home/node/.camofox

# Prefer a domestic Debian mirror to reduce transient DNS/download failures
# during Docker builds in this environment.
RUN set -eux; \
    if [ -f /etc/apt/sources.list.d/debian.sources ]; then \
      sed -i 's|http://deb.debian.org/debian|http://mirrors.tuna.tsinghua.edu.cn/debian|g' /etc/apt/sources.list.d/debian.sources; \
      sed -i 's|http://deb.debian.org/debian-security|http://mirrors.tuna.tsinghua.edu.cn/debian-security|g' /etc/apt/sources.list.d/debian.sources; \
    fi; \
    if [ -f /etc/apt/sources.list ]; then \
      sed -i 's|http://deb.debian.org/debian|http://mirrors.tuna.tsinghua.edu.cn/debian|g' /etc/apt/sources.list; \
      sed -i 's|http://deb.debian.org/debian-security|http://mirrors.tuna.tsinghua.edu.cn/debian-security|g' /etc/apt/sources.list; \
    fi

# Install system dependencies for Camoufox/Firefox (Playwright Firefox runtime deps)
# Docker Desktop networking can be flaky mid-build, so make apt more tolerant
# to transient DNS/download failures.
RUN set -eux; \
    echo 'Acquire::Retries "8"; Acquire::http::Timeout "30"; Acquire::https::Timeout "30";' > /etc/apt/apt.conf.d/80-retries; \
    apt-get update; \
    apt-get install -y --fix-missing --no-install-recommends \
      xvfb \
      x11vnc \
      novnc \
      websockify \
      libgtk-3-0 \
      libdbus-glib-1-2 \
      libxt6 \
      libx11-xcb1 \
      libasound2 \
      libdrm2 \
      libgbm1 \
      libxcomposite1 \
      libxcursor1 \
      libxdamage1 \
      libxfixes3 \
      libxi6 \
      libxrandr2 \
      libxrender1 \
      libxss1 \
      libxtst6 \
      libnss3 \
      libnspr4 \
      libatk1.0-0 \
      libatk-bridge2.0-0 \
      libcups2 \
      libpango-1.0-0 \
      libpangocairo-1.0-0 \
      libxkbcommon0 \
      libxshmfence1 \
      fonts-freefont-ttf \
      fonts-liberation \
      fonts-noto \
      fonts-noto-color-emoji \
      fontconfig \
      ca-certificates \
      curl \
      python3 \
      git \
      make \
      g++; \
    rm -rf /var/lib/apt/lists/*

# Debian's novnc package installs static assets under /usr/share/novnc.
# Keep the upstream /opt/noVNC path contract for the application code.
RUN ln -s /usr/share/novnc /opt/noVNC

# Install yt-dlp for YouTube transcript extraction
RUN curl --retry 8 --retry-all-errors -L "https://github.com/yt-dlp/yt-dlp/releases/download/${YT_DLP_VERSION}/yt-dlp" -o /usr/local/bin/yt-dlp \
	&& chmod +x /usr/local/bin/yt-dlp

# Install production deps only (as non-root)
COPY package*.json ./
RUN chown -R node:node /app
USER node
RUN npm_config_nodedir=/usr/local npm ci --omit=dev

# Copy built output
COPY --from=builder --chown=node:node /app/dist/ ./dist/
COPY --from=builder --chown=node:node /app/plugin.ts ./
COPY --from=builder --chown=node:node /app/openclaw.plugin.json ./

COPY --chown=node:node build-assets/ /app/build-assets/

# Seed the Linux/arm64 Camoufox binary from a locally downloaded release archive when available,
# otherwise fall back to a proxied public release URL for public repository users.
RUN if [ -f /app/build-assets/camoufox-lin.arm64.zip ]; then cp /app/build-assets/camoufox-lin.arm64.zip /tmp/camoufox-lin.arm64.zip; else curl --retry 8 --retry-all-errors -L "${CAMOUFOX_LINUX_ARM64_URL}" -o /tmp/camoufox-lin.arm64.zip; fi

RUN python3 - <<'PY'
import json
import os
import pathlib
import zipfile

install_dir = pathlib.Path("/home/node/.cache/camoufox")
install_dir.mkdir(parents=True, exist_ok=True)

with zipfile.ZipFile("/tmp/camoufox-lin.arm64.zip") as zf:
    zf.extractall(install_dir)

version = os.environ["CAMOUFOX_VERSION"]
release = os.environ["CAMOUFOX_RELEASE"]
(install_dir / "version.json").write_text(
    json.dumps({"version": version, "release": release}),
    encoding="utf-8",
)
(install_dir / "camoufox-bin").chmod(0o755)
PY

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3     CMD curl -f http://localhost:9377/health || exit 1

EXPOSE 9377
EXPOSE 6080
ENV PORT=9377
ENV CAMOFOX_PORT=9377
ENV NODE_ENV=production

# Persistent data directory (profiles/cookies/downloads) — mount with `-v ~/.camofox:/home/node/.camofox` to persist across container rebuilds
VOLUME /home/node/.camofox

CMD ["node", "dist/src/server.js"]
