#!/usr/bin/env bash
set -euo pipefail
umask 077
db=${1:-}
[[ $db =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]] || { echo 'Provide a simple database name' >&2; exit 2; }
dir=${2:-"$HOME/mysql-lab-backups"}
mkdir -p -- "$dir"
stage=$(mktemp -d "$dir/.partial.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
mysqldump --no-tablespaces --single-transaction --quick --skip-lock-tables "$db" | gzip > "$stage/data.sql.gz"
gzip -t "$stage/data.sql.gz"
(
  cd "$stage"
  sha256sum data.sql.gz > SHA256SUMS
)
dest="$dir/${db}_$(date -u +%Y%m%dT%H%M%SZ)_${stage##*.}"
mv -T -- "$stage" "$dest"
printf '%s\n' "$dest"
