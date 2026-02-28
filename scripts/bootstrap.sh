#!/usr/bin/env bash
set -euo pipefail

WORKTREE="${RIFT_WORKTREE:-main}"

# Derive deterministic ports from worktree name
hash=$(echo -n "$WORKTREE" | shasum | tr -d 'a-f ' | cut -c1-4)
BASE=$(( (hash % 7000) + 3000 ))
BACKEND_PORT=$BASE
FRONTEND_PORT=$(( BASE + 1 ))

DB_PORT=5432
DB_NAME="rift_${WORKTREE//[^a-zA-Z0-9]/_}"
DB_USER="rift"
DB_PASSWORD="rift"

echo "Bootstrapping worktree: $WORKTREE"
echo "  Backend port:  $BACKEND_PORT"
echo "  Frontend port: $FRONTEND_PORT"
echo "  DB name:       $DB_NAME"

# Write backend .env
cat > apps/backend/.env <<EOF
PORT=$BACKEND_PORT
DB_HOST=localhost
DB_PORT=$DB_PORT
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
DB_NAME=$DB_NAME
DB_SYNC=true
EOF

# Write frontend .env
cat > apps/frontend/.env <<EOF
VITE_API_URL=http://localhost:$BACKEND_PORT
EOF

# Create database if it doesn't exist
echo "Waiting for postgres..."
for i in $(seq 1 30); do
  if pg_isready -h localhost -p "$DB_PORT" -U "$DB_USER" >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

if pg_isready -h localhost -p "$DB_PORT" -U "$DB_USER" >/dev/null 2>&1; then
  EXISTS=$(PGPASSWORD=$DB_PASSWORD psql -h localhost -p "$DB_PORT" -U "$DB_USER" -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$DB_NAME'")
  if [ "$EXISTS" != "1" ]; then
    echo "Creating database: $DB_NAME"
    PGPASSWORD=$DB_PASSWORD psql -h localhost -p "$DB_PORT" -U "$DB_USER" -d postgres -c "CREATE DATABASE \"$DB_NAME\""
  else
    echo "Database $DB_NAME already exists"
  fi
else
  echo "Warning: postgres not ready, skipping database creation"
fi

echo "Bootstrap complete!"
