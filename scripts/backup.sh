#!/bin/bash
set -euo pipefail

WEB_DIR="/var/www/html"
BACKUP_DIR="/var/backups/club-website"
LOG_DIR="/var/log/club-website"
LOG_FILE="$LOG_DIR/backup.log"

if [[ "$EUID" -ne 0 ]]; then
    echo "Please run this script using sudo."
    exit 1
fi

if [[ ! -d "$WEB_DIR" ]]; then
    echo "Website directory does not exist: $WEB_DIR"
    exit 1
fi

mkdir -p "$BACKUP_DIR"
mkdir -p "$LOG_DIR"

DATE=$(date +"%Y-%m-%d_%H-%M-%S")

BACKUP_FILE="$BACKUP_DIR/club-website-$DATE.tar.gz"

tar -czf "$BACKUP_FILE" -C "$WEB_DIR" .

echo "$(date): Backup successfully created: $BACKUP_FILE" >> "$LOG_FILE"

echo "Backup completed successfully!"
echo "Backup saved to: $BACKUP_FILE"
