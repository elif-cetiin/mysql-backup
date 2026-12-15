#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:?Provide a backup folder}"
sha256sum -c SHA256SUMS
gzip -t data.sql.gz
