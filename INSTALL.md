# INSTALL

These steps rebuild the whole club website server from a fresh
CentOS Stream installation. Every command is run as **root**
(log in as root, or run `su -` first).

| Part | Author | Script |
|------|--------|--------|
| 1. Get the project | Gianluca Zambito | – |
| 2. Website, services and scheduling | Giuliano Di Fulvio | `scripts/setup_website.sh` |
| 3. Users and security | Daniel Corcuera | `scripts/users_security.sh` |
| 4. Automation scripts | Gianluca Zambito | `scripts/backup.sh`, `scripts/create_users.sh`, `scripts/site-check.sh` |
| 5. Test everything | All | `scripts/test_all.sh` |

Run the parts **in this order**: Part 3 needs the `/var/www/html`
folder that Apache creates in Part 2.

---

## Part 1: Get the project

### 1.1 Requirements

- CentOS Stream installed, with network access
- A root password

Install Git and OpenSSL:

    dnf install -y git openssl

### 1.2 Clone the repository

    git clone https://github.com/DanielCL198/Unix_FinalProject.git
    cd Unix_FinalProject

All the following commands are run from this folder.

---

## Part 2: Website, services and scheduling

Written by Giuliano Di Fulvio.

Run:

    ./scripts/setup_website.sh

The script does the following:

1. Installs Apache (`httpd`) and enables it so it starts now and at every boot.
2. Copies `website/index.html` to `/var/www/html/` and restores its SELinux label.
3. Opens the firewall for HTTP.
4. Installs `config/httpd-restart.conf` as a systemd override, so
   systemd restarts Apache 5 seconds after it crashes or is killed.
5. Copies the three automation scripts to `/usr/local/bin/`.
6. Installs `config/club-website.cron` to `/etc/cron.d/club-website`.
   It runs the backup every day at 2:00 AM and the Apache check every
   10 minutes.

### Check it worked

    systemctl status httpd
    curl http://localhost

From another computer on the network, open `http://<server-ip>`
in a browser (the script prints the IP at the end).

---

## Part 3: Users and security

Written by Daniel Corcuera.

Run:

    ./scripts/users_security.sh

The script does the following:

1. Creates the `webteam` group for website editors.
2. Creates three accounts: `jason` and `lucia` (editors, added to
   `webteam`) and `guest` (can only view the site). Each gets a
   temporary password, printed on screen, that must be changed at
   first login.
3. Sets `PermitRootLogin no` in `/etc/ssh/sshd_config` and restarts
   `sshd`. The restart is required because sshd only reads its
   config when it starts.
4. Puts SELinux in enforcing mode.
5. Gives `/var/www/html` to the `webteam` group with permissions
   `rwx` for the owner and group and `r-x` for others. The folders
   get the setgid bit, so new files created there stay in the
   `webteam` group.

### Check it worked

    groups jason lucia guest
    sshd -T | grep -i permitrootlogin      # permitrootlogin no
    getenforce                             # Enforcing
    ls -ld /var/www/html                   # drwxrwsr-x root webteam

Try writing to the website as each type of user:

    su - guest -c "touch /var/www/html/test.txt"   # Permission denied
    su - lucia -c "touch /var/www/html/test.txt"   # works
    rm /var/www/html/test.txt

(The first `su -` to a new account asks you to set its new password.)

Try logging in as root over SSH. It should be refused:

    ssh root@localhost

---

## Part 4: Automation scripts

Written by Gianluca Zambito.

The scripts are already installed in `/usr/local/bin/` and scheduled
by Part 2. They can also be run by hand from the repository folder.

| Script | What it does | Writes to |
|--------|--------------|-----------|
| `scripts/backup.sh` | Compresses `/var/www/html` into a dated `.tar.gz` | `/var/backups/club-website/`, log in `/var/log/club-website/backup.log` |
| `scripts/create_users.sh USERNAME` | Creates a new club member in `webteam` with a temporary password | the user account |
| `scripts/site-check.sh` | Restarts Apache if it is down | `/var/log/club-website/site-check.log` |

### Backup

    ./scripts/backup.sh
    ls -lh /var/backups/club-website/
    cat /var/log/club-website/backup.log

### Add a club member

    ./scripts/create_users.sh charlie
    groups charlie

### Website monitoring

    systemctl stop httpd
    ./scripts/site-check.sh
    systemctl status httpd
    cat /var/log/club-website/site-check.log

### Scheduled tasks

    cat /etc/cron.d/club-website
    systemctl status crond

---

## Part 5: Test everything

Run the full test script:

    ./scripts/test_all.sh

It checks users, permissions, SSH, SELinux, Apache, the firewall,
automatic restart, all three scripts and cron, and prints PASS or
FAIL for each check. It ends with `Result: N passed, 0 failed` when
everything is set up correctly.

The test briefly stops and kills Apache to check that it recovers,
and creates and then deletes a temporary user called `lia_testuser`.
