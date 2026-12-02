#!/bin/bash
# Checks that the whole project is set up correctly and prints PASS/FAIL for
# each check. Run it after following INSTALL.md (it can also be used for the
# live demo).
#
# Note: it briefly stops and kills Apache to test recovery, and creates then
# deletes a temporary user called "lia_testuser".
#
# Run as root from the repository folder:  ./scripts/test_all.sh

set -u

if [[ "$EUID" -ne 0 ]]; then
    echo "Please run this script as root."
    exit 1
fi

cd "$(dirname "$0")/.."

# Run a command as another user (without logging in, so the forced
# password change on new accounts doesn't get in the way)
as_user() {
    local name="$1"
    shift
    setpriv --reuid="$name" --regid="$name" --init-groups "$@"
}
export -f as_user

PASSED=0
FAILED=0

check() {
    local description="$1"
    shift
    if "$@" &> /dev/null; then
        echo "  PASS  $description"
        PASSED=$((PASSED + 1))
    else
        echo "  FAIL  $description"
        FAILED=$((FAILED + 1))
    fi
}

check_not() {
    local description="$1"
    shift
    if "$@" &> /dev/null; then
        echo "  FAIL  $description"
        FAILED=$((FAILED + 1))
    else
        echo "  PASS  $description"
        PASSED=$((PASSED + 1))
    fi
}

echo "== Users and security"
check     "webteam group exists"                  getent group webteam
check     "jason is in webteam"                   bash -c 'id -nG jason | grep -qw webteam'
check     "lucia is in webteam"                   bash -c 'id -nG lucia | grep -qw webteam'
check_not "guest is NOT in webteam"               bash -c 'id -nG guest | grep -qw webteam'
check     "lucia can write to /var/www/html"      bash -c 'as_user lucia touch /var/www/html/.lia_test && rm -f /var/www/html/.lia_test'
check_not "guest cannot write to /var/www/html"   bash -c 'as_user guest touch /var/www/html/.lia_test'
check     "root login over SSH is disabled"       bash -c 'sshd -T | grep -qi "^permitrootlogin no"'
check     "sshd is running"                       systemctl is-active sshd
check     "SELinux is enforcing"                  bash -c '[[ $(getenforce) == Enforcing ]]'

echo "== Website and services"
check     "httpd is running"                      systemctl is-active httpd
check     "httpd starts at boot"                  systemctl is-enabled httpd
check     "firewall allows http"                  bash -c 'firewall-cmd --list-services | grep -qw http'
check     "website is served on localhost"        bash -c 'curl -s http://localhost | grep -q "Computer Club"'
check     "auto-restart override installed"       test -f /etc/systemd/system/httpd.service.d/restart.conf

pkill -9 httpd
sleep 8
check     "httpd comes back after being killed"  systemctl is-active httpd

echo "== Scripts"
check     "backup.sh refuses to run without root" bash -c 'as_user guest bash -s < scripts/backup.sh | grep -q "Please run"'
check     "backup.sh runs"                        ./scripts/backup.sh
LATEST_BACKUP=$(ls -t /var/backups/club-website/*.tar.gz 2> /dev/null | head -1)
check     "backup archive contains index.html"    bash -c "tar -tzf '$LATEST_BACKUP' | grep -q index.html"
check     "backup was logged"                     grep -q "Backup successfully created" /var/log/club-website/backup.log

userdel -r lia_testuser &> /dev/null
check     "create_users.sh creates a user"        ./scripts/create_users.sh lia_testuser
check     "new user is in webteam"                bash -c 'id -nG lia_testuser | grep -qw webteam'
check     "new user must change password"         bash -c 'chage -l lia_testuser | grep -q "must be changed"'
check_not "create_users.sh rejects a duplicate"   ./scripts/create_users.sh lia_testuser
check_not "create_users.sh rejects a bad name"    ./scripts/create_users.sh 'Bad Name!'
userdel -r lia_testuser &> /dev/null

systemctl stop httpd
check     "site-check.sh restarts a stopped httpd" ./scripts/site-check.sh
check     "httpd is running again"                systemctl is-active httpd
check     "site-check was logged"                 grep -q "Apache is DOWN" /var/log/club-website/site-check.log

echo "== Scheduling"
check     "crond is running"                      systemctl is-active crond
check     "cron schedule installed"               test -f /etc/cron.d/club-website
check     "installed scripts are executable"      test -x /usr/local/bin/backup.sh -a -x /usr/local/bin/create_users.sh -a -x /usr/local/bin/site-check.sh

echo
echo "Result: $PASSED passed, $FAILED failed"
[[ "$FAILED" -eq 0 ]]
