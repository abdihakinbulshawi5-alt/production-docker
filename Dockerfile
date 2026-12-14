FROM node:24-bookworm-slim AS dependencies

WORKDIR /app

COPY app/package.json app/package-lock.json ./

RUN npm ci --omit=dev \
    && npm cache clean --force


FROM node:24-bookworm-slim AS production

ENV NODE_ENV=production
ENV PORT=3000

WORKDIR /app

COPY --from=dependencies --chown=node:node /app/node_modules ./node_modules
COPY --chown=node:node app/package.json ./package.json
COPY --chown=node:node app/src ./src

USER node

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:3000/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"


CMD ["node", "src/server.js"]
