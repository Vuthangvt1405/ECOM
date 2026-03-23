#!/bin/sh
set -eu

echo "Generating Prisma client for backend"
npx prisma generate --schema=/app/server/prisma/schema.prisma

echo "Applying Prisma migrations"
npx prisma migrate deploy --schema=/app/prisma/schema.prisma

echo "Starting backend"
exec node app.js
