#!/bin/sh
# Writes one complete backup of the database.
#
#   DATABASE_URL=... infra/backup.sh <folder>
#
# The file holds people's diaries. Keep it encrypted, away from personal
# computers, and delete it when its time is over (docs/07-operations/30).
set -eu
folder=${1:?Give the folder for the backup}
: "${DATABASE_URL:?Set DATABASE_URL}"
umask 077
mkdir -p "$folder"
file="$folder/beyond-diary-$(date -u +%Y%m%dT%H%M%SZ).dump"
# Under another name until it is complete, so half a backup is never trusted.
trap 'rm -f "$file.part"' EXIT
pg_dump --format=custom --no-owner --no-privileges --file="$file.part" "$DATABASE_URL"
pg_restore --list "$file.part" >/dev/null
mv "$file.part" "$file"
echo "$file"
