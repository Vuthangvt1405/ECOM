# Docker deployment

This repo now supports a three-container production deployment:

- `frontend`: Next.js app on port `3000` inside the compose network.
- `backend`: Express API on port `3001` inside the compose network.
- `mysql`: private MySQL service that is only reachable from the compose network.

## Files added

- `Dockerfile.frontend` builds the Next.js app and runs the standalone production server.
- `server/Dockerfile` builds the Express backend image.
- `server/docker-entrypoint.sh` generates Prisma, runs `prisma migrate deploy`, then starts `node app.js`.
- `compose.yml` runs the full stack with isolated networking and named project resources.
- `.env.compose.example` documents the deploy-time environment variables.

## Local development note

`npm run dev` in the project root no longer runs `prisma generate` automatically. On Windows, that avoids Prisma engine rename failures caused by file locks. Generate Prisma explicitly when needed:

```bash
npm run db:generate
```

If you run a local production build outside Docker, run `npm run db:generate` first and then `npm run build`.

The frontend Docker image runs `npm run db:generate` before `npm run build`, and the backend container runs Prisma generation plus migrations during startup.

## Deploy with Docker Compose

1. Copy the example environment file and fill in real values:

```bash
cp .env.compose.example .env.compose
```

2. Update these values for your VPS or domain:

- `NEXTAUTH_URL` and `FRONTEND_URL`: public frontend URL.
- `NEXT_PUBLIC_API_BASE_URL`: public backend URL that browsers should call.
- `MYSQL_PASSWORD`, `MYSQL_ROOT_PASSWORD`, `NEXTAUTH_SECRET`: strong secrets.
- `FRONTEND_PORT`, `BACKEND_PORT`: host ports to publish. Defaults are `3100` and `3101`.

3. Build and start the stack:

```bash
docker compose --env-file .env.compose up -d --build
```

4. Inspect status and logs:

```bash
docker compose --env-file .env.compose ps
docker compose --env-file .env.compose logs -f backend frontend
```

5. Stop the stack:

```bash
docker compose --env-file .env.compose down
```

6. Stop the stack and remove the MySQL volume too:

```bash
docker compose --env-file .env.compose down -v
```

## Notes

- MySQL is not published to the host, so it stays isolated inside the compose network.
- The backend waits for MySQL health, then applies Prisma migrations from the root `prisma` directory.
- The frontend receives its public API URL at build time and runtime through `NEXT_PUBLIC_API_BASE_URL`.
- Both app containers connect to MySQL through the internal hostname `mysql`.
