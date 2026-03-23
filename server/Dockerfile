FROM node:20-bookworm-slim

WORKDIR /app/server

COPY server/package.json server/package-lock.json ./
RUN npm ci --omit=dev

COPY server ./
COPY prisma /app/prisma

RUN chmod +x /app/server/docker-entrypoint.sh

ENV NODE_ENV=production
ENV PORT=3001

EXPOSE 3001

ENTRYPOINT ["/app/server/docker-entrypoint.sh"]
