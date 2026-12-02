#!/bin/bash
# Part 1: Users and Security (Daniel Corcuera)
#
# Creates the club accounts and the webteam group, blocks root login over SSH,
# makes sure SELinux is enforcing and gives webteam write access to the website.
# Safe to run more than once: anything that already exists is skipped.
#
# Run as root:  ./scripts/users_security.sh

set -euo pipefail

GROUP="webteam"
EDITORS=("jason" "lucia")   # can edit the website
VIEWERS=("guest")           # can only view it in a browser
WEB_DIR="/var/www/html"
SSHD_CONFIG="/etc/ssh/sshd_config"

if [[ "$EUID" -ne 0 ]]; then
    echo "Please run this script as root."
    exit 1
fi

# 1. Group for website editors
if getent group "$GROUP" > /dev/null; then
    echo "Group $GROUP already exists."
else
    groupadd "$GROUP"
    echo "Created group $GROUP."
fi

# 2. User accounts with a temporary password (must be changed at first login)
create_user() {
    local name="$1"
    if id "$name" &> /dev/null; then
        echo "User $name already exists."
        return
    fi
    useradd -m -s /bin/bash "$name"
    local temp_password
    temp_password=$(openssl rand -base64 12)
    echo "$name:$temp_password" | chpasswd
    chage -d 0 "$name"
    echo "Created user $name (temporary password: $temp_password)"
}

for user in "${EDITORS[@]}" "${VIEWERS[@]}"; do
    create_user "$user"
done

for user in "${EDITORS[@]}"; do
    gpasswd -a "$user" "$GROUP" > /dev/null
done

for user in "${EDITORS[@]}" "${VIEWERS[@]}"; do
    groups "$user"
done

# 3. Block root login over SSH
# Replaces the PermitRootLogin line (commented or not), or adds one if missing.
if grep -qE '^#?PermitRootLogin' "$SSHD_CONFIG"; then
    sed -i -E 's/^#?PermitRootLogin.*/PermitRootLogin no/' "$SSHD_CONFIG"
else
    echo "PermitRootLogin no" >> "$SSHD_CONFIG"
fi

# sshd only reads its config when it starts, so it has to be restarted.
sshd -t
systemctl restart sshd
echo "Root login over SSH disabled."

# 4. SELinux in enforcing mode
if [[ "$(getenforce)" == "Disabled" ]]; then
    echo "WARNING: SELinux is disabled. Set SELINUX=enforcing in /etc/selinux/config and reboot."
else
    setenforce 1
    sed -i -E 's/^SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
    echo "SELinux mode: $(getenforce)"
fi

# 5. Website folder: webteam can write, everyone else can only read
# Needs Apache installed first (Part 2), because that creates /var/www/html.
if [[ -d "$WEB_DIR" ]]; then
    chgrp -R "$GROUP" "$WEB_DIR"
    chmod -R u=rwX,g=rwX,o=rX "$WEB_DIR"
    # setgid bit on folders: new files stay in the webteam group
    find "$WEB_DIR" -type d -exec chmod g+s {} +
    echo "Permissions set on $WEB_DIR."
else
    echo "WARNING: $WEB_DIR does not exist yet. Run setup_website.sh, then run this script again."
fi

echo "Users and security setup complete."
