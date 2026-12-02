#!/bin/bash
# Part 2: Website, service management and scheduling (Giuliano Di Fulvio)
#
# Installs Apache, publishes the club website, opens the firewall, makes Apache
# restart automatically if it crashes, installs the project scripts and
# schedules them with cron.
#
# Run as root from the repository folder:  ./scripts/setup_website.sh

set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
    echo "Please run this script as root."
    exit 1
fi

# Always work from the repository root, wherever the script is called from
cd "$(dirname "$0")/.."

# 1. Install Apache and start it now and at every boot
dnf install -y httpd
systemctl enable --now httpd

# 2. Publish the website
cp website/index.html /var/www/html/index.html
restorecon -R /var/www/html   # give the copied file the right SELinux label

# 3. Open the firewall for HTTP
firewall-cmd --permanent --add-service=http
firewall-cmd --reload

# 4. Restart Apache automatically if it crashes
mkdir -p /etc/systemd/system/httpd.service.d
cp config/httpd-restart.conf /etc/systemd/system/httpd.service.d/restart.conf
systemctl daemon-reload
systemctl restart httpd

# 5. Install the automation scripts
install -m 755 scripts/backup.sh       /usr/local/bin/backup.sh
install -m 755 scripts/create_users.sh /usr/local/bin/create_users.sh
install -m 755 scripts/site-check.sh   /usr/local/bin/site-check.sh

# 6. Schedule them with cron
dnf install -y cronie
systemctl enable --now crond
install -m 644 config/club-website.cron /etc/cron.d/club-website

echo
echo "Website setup complete. Open http://$(hostname -I | awk '{print $1}') in a browser."
