# Rift Demo

A simple todo task app demonstrating parallel AI development with [Rift](https://rift.priyashpatil.com).

## Stack

- **Frontend** — React + Vite + TanStack Query
- **Backend** — NestJS + Sequelize ORM
- **Database** — PostgreSQL 18

## Prerequisites

- Node.js 18+
- Docker
- [Rift](https://rift.priyashpatil.com) (for parallel worktree development)

## Getting Started

```bash
# Start postgres
docker compose up -d

# Install dependencies
npm install

# Copy env files
cp apps/backend/.env.example apps/backend/.env
cp apps/frontend/.env.example apps/frontend/.env

# Run both apps
npm run dev
```

- Frontend: http://localhost:5173
- Backend: http://localhost:3000

## Scripts

| Command | Description |
|---------|-------------|
| `npm run dev` | Start frontend and backend concurrently |
| `npm run dev:frontend` | Start frontend only |
| `npm run dev:backend` | Start backend only |
| `npm run build:frontend` | Build frontend |
| `npm run build:backend` | Build backend |

## Project Structure

```
apps/
  backend/       NestJS API
  frontend/      React SPA
scripts/
  bootstrap.sh   Rift worktree bootstrap script
```

## Rift Worktree Development

Each worktree gets its own database and ports via `scripts/bootstrap.sh`:

```bash
rift open my-feature
```

This automatically:
- Derives deterministic ports from the worktree name
- Creates a per-worktree database (`rift_<worktree>`)
- Generates `.env` files for both apps
- Starts postgres via docker compose
