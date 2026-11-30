# Deployment Guide

## Prerequisites

- Docker & Docker Compose
- Domain + reverse proxy (Nginx/Caddy) recommended for HTTPS
- PostgreSQL 16+ and Redis 7+ (included in compose)

## 1. Configure secrets

```bash
cp .env.production.example .env.production
# Edit all CHANGE-ME values — especially JWT_SECRET (32+ chars)
```

Generate a strong JWT secret:

```bash
openssl rand -base64 48
```

## 2. Build & run (production)

```bash
docker compose -f docker-compose.prod.yml --env-file .env.production up -d --build
```

Services:

| Service  | Port | Notes                          |
|----------|------|--------------------------------|
| Frontend | 3000 | Next.js standalone             |
| Backend  | 4000 | API prefix `/api/v1`           |
| PostgreSQL | —  | Internal network only          |
| Redis    | —    | Internal network only          |

Health check: `GET http://localhost:4000/api/v1/health`

## 3. First administrator

`db:seed` only creates demo data with public passwords, so it refuses to run in
production. Set `ADMIN_SETUP_SECRET` on the backend, then call once:

```bash
curl -X POST http://localhost:4000/api/v1/auth/make-admin \
  -H "Content-Type: application/json" \
  -d '{"email":"<email>","password":"<strong password>","fullName":"<name>","secret":"<ADMIN_SETUP_SECRET>"}'
```

Remove `ADMIN_SETUP_SECRET` afterwards. `docker-compose.prod.yml` does not pass
it through yet, so add it to the backend `environment` for this step.

## 4. Reverse proxy (recommended)

Terminate TLS at Nginx/Caddy and proxy:

- `https://your-domain.com` → `frontend:3000`
- `https://api.your-domain.com` → `backend:4000`

Set `FRONTEND_URL`, `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_WS_URL` to your public URLs.

## 5. Security checklist

- [ ] Strong `JWT_SECRET` (32+ characters)
- [ ] Unique PostgreSQL/Redis passwords
- [ ] `NODE_ENV=production` (disables Swagger)
- [ ] HTTPS only in production
- [ ] Firewall: expose only 80/443, not 5432/6379
- [ ] Remove `ADMIN_SETUP_SECRET` after creating the first admin
- [ ] Review CORS `FRONTEND_URL` matches your domain exactly

## 6. Manual deploy (without Docker)

### Backend

```bash
cd backend
cp ../.env.example .env   # then edit the secrets
pnpm install --frozen-lockfile
pnpm run build
pnpm run db:migrate       # empty database only
pnpm run start:prod
```

### Frontend

```bash
cd frontend
cp .env.local.example .env.local  # set NEXT_PUBLIC_* URLs
npm ci
npm run build
npm run start
```

## 7. Updates

```bash
docker compose -f docker-compose.prod.yml --env-file .env.production up -d --build
```
