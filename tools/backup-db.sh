#!/usr/bin/env bash
# Backup diario de la BD SQLite de Study Platform (styp).
# Ejecutado por el timer de usuario styp-backup.timer.
set -euo pipefail

cd /home/gabo/proyectos/styp

DB="data/app.db"
DIR="data/backups"
TS="$(date +%Y%m%d-%H%M%S)"
OUT="$DIR/app-$TS.db"

mkdir -p "$DIR"
sqlite3 "$DB" ".backup '$OUT'"

# Residuos de WAL no forman parte del .backup; los ignoro.
sha256sum "$OUT" > "$OUT.sha256"

# Retención: 14 días.
find "$DIR" -name 'app-*.db' -mtime +14 -delete
find "$DIR" -name 'app-*.db.sha256' -mtime +14 -delete

echo "$OUT"
