#!/bin/bash
set -euo pipefail

GROUP="webteam"

if [[ "$EUID" -ne 0 ]]; then
    echo "Please run this script using sudo."
    exit 1
fi

if [[ $# -ne 1 ]]; then
    echo "Usage: sudo ./scripts/create_users.sh username"
    exit 1
fi

USERNAME="$1"

if [[ ! "$USERNAME" =~ ^[a-z_][a-z0-9_-]*[$]?$ ]]; then
    echo "Invalid username."
    exit 1
fi

if ! getent group "$GROUP" > /dev/null; then
    echo "Error: The webteam group does not exist."
    exit 1
fi

if id "$USERNAME" &>/dev/null; then
    echo "Error: User $USERNAME already exists."
    exit 1
fi

useradd -m -s /bin/bash "$USERNAME"

usermod -aG "$GROUP" "$USERNAME"

TEMP_PASSWORD=$(openssl rand -base64 18)

echo "$USERNAME:$TEMP_PASSWORD" | chpasswd

chage -d 0 "$USERNAME"

echo "User $USERNAME successfully created!"
echo "Added to group: $GROUP"
echo "Temporary password: $TEMP_PASSWORD"
echo "The user must change their password at first login."
