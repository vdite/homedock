FROM node:24-alpine

# Pull in Alpine security fixes that are newer than the base image, and drop
# npm, npx, corepack and yarn: homedock has no dependencies and only needs the
# node binary at runtime. Their bundled packages (tar, brace-expansion, ...)
# were most of the image's reported vulnerabilities.
RUN apk upgrade --no-cache && \
    rm -rf /usr/local/lib/node_modules /opt/yarn* \
      /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack \
      /usr/local/bin/yarn /usr/local/bin/yarnpkg

ENV NODE_ENV=production \
    PORT=8080 \
    DATA_DIR=/data

WORKDIR /app

COPY --chown=node:node package.json server.js store.js ./
COPY --chown=node:node public ./public
COPY --chown=node:node LICENSE ./LICENSE

RUN mkdir -p /data && chown node:node /data

USER node
EXPOSE 8080
VOLUME ["/data"]

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- "http://127.0.0.1:${PORT}/healthz" >/dev/null || exit 1

CMD ["node", "server.js"]
