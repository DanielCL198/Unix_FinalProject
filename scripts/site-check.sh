#!/bin/bash

set -u

SERVICE="httpd"
LOG_DIR="/var/log/club-website"
LOG_FILE="$LOG_DIR/site-check.log"

if [[ "$EUID" -ne 0 ]]; then
    echo "Please run this script using sudo."
    exit 1
fi

mkdir -p "$LOG_DIR"

if systemctl is-active --quiet "$SERVICE"; then

    echo "$(date): Apache is running normally." >> "$LOG_FILE"
    echo "Apache is running."

else

    echo "$(date): Apache is DOWN. Attempting restart." >> "$LOG_FILE"

    # Attempt to restart Apache
    if systemctl restart "$SERVICE"; then

        if systemctl is-active --quiet "$SERVICE"; then
            echo "$(date): Apache successfully restarted." >> "$LOG_FILE"
            echo "Apache successfully restarted!"
        else
            echo "$(date): Apache failed to become active." >> "$LOG_FILE"
            echo "Apache failed to start."
            exit 1
        fi

    else
        echo "$(date): Apache restart command failed." >> "$LOG_FILE"
        echo "Unable to restart Apache."
        exit 1
    fi

fi
