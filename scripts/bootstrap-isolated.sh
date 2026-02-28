#!/usr/bin/env bash
set -euo pipefail

WORKTREE="${RIFT_WORKTREE:-main}"

# Derive deterministic ports from worktree name
hash=$(echo -n "$WORKTREE" | shasum | tr -d 'a-f ' | cut -c1-4)
BASE=$(( (hash % 7000) + 3000 ))
BACKEND_PORT=$BASE
FRONTEND_PORT=$(( BASE + 1 ))
DB_PORT=$(( BASE + 2 ))

echo "Bootstrapping worktree: $WORKTREE"
echo "  Backend port:  $BACKEND_PORT"
echo "  Frontend port: $FRONTEND_PORT"
echo "  DB port:       $DB_PORT"

# Write root .env for docker-compose port mapping
cat > .env <<EOF
BACKEND_PORT=$BACKEND_PORT
FRONTEND_PORT=$FRONTEND_PORT
DB_PORT=$DB_PORT
EOF

# Write backend .env
cat > apps/backend/.env <<EOF
PORT=3000
DB_HOST=postgres
DB_PORT=5432
DB_USER=rift
DB_PASSWORD=rift
DB_NAME=rift
DB_SYNC=true
EOF

# Write frontend .env
cat > apps/frontend/.env <<EOF
VITE_API_URL=http://localhost:$BACKEND_PORT
EOF

echo "Bootstrap complete!"
