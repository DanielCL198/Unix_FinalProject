# Unix Final Project: Club Website Server

## 1. Project Description

This project is a GNU/Linux web hosting system for a school club
(the Computer Club).

A CentOS Stream machine hosts the club website with Apache.
User accounts have different permissions: members of the
`webteam` group can edit the website, while other users can
only view it in a browser.

Bash scripts automate backups, new member accounts and website
monitoring, and cron runs them on a schedule.

## 2. Team Members and Responsibilities

| Member | Responsibilities |
|--------|------------------|
| Daniel Corcuera | User accounts, groups, permissions, SELinux and SSH security |
| Giuliano Di Fulvio | Apache installation, website, firewall, service management and scheduling |
| Gianluca Zambito | Bash automation scripts, GitHub repository and documentation |

## 3. Features

- Apache web server hosting the club website
- Multiple Linux user accounts with different permissions
- A `webteam` group for website editors
- Root login over SSH disabled
- SELinux in enforcing mode
- Firewall open for HTTP only
- Apache restarts automatically if it crashes (systemd)
- Automated website backups
- Automated club member account creation
- Website monitoring that restarts Apache if it is down
- Scheduled tasks with cron

## 4. Repository Structure

    README.md              this file
    INSTALL.md             step-by-step setup from a fresh CentOS install
    COMPARISON.md          technical choices we compared
    website/index.html     the club website
    config/
      httpd-restart.conf   systemd override: restart Apache on crash
      club-website.cron    cron schedule for the scripts
    scripts/
      setup_website.sh     Part 2: Apache, firewall, scripts, cron
      users_security.sh    Part 3: users, groups, SSH, SELinux, permissions
      backup.sh            backs up the website
      create_users.sh      adds a new club member
      site-check.sh        restarts Apache if it is down
      test_all.sh          checks the whole setup (PASS/FAIL)

## 5. Scripts

All scripts must be run as root.

| Script | Usage | Purpose |
|--------|-------|---------|
| `backup.sh` | `./scripts/backup.sh` | Creates a dated `.tar.gz` of `/var/www/html` in `/var/backups/club-website/` |
| `create_users.sh` | `./scripts/create_users.sh USERNAME` | Creates a user in `webteam` with a temporary password that must be changed at first login |
| `site-check.sh` | `./scripts/site-check.sh` | Restarts Apache if it is stopped and logs to `/var/log/club-website/site-check.log` |
| `test_all.sh` | `./scripts/test_all.sh` | Runs every check and prints PASS/FAIL |

## 6. Scheduled Tasks

Defined in `config/club-website.cron`, installed to `/etc/cron.d/club-website`:

| Task | When |
|------|------|
| Website backup | Every day at 2:00 AM |
| Apache check | Every 10 minutes |

## 7. Installation

See [HowToInstall.docx](HowToInstall.docx).

## 8. Challenges

**Blocking root login over SSH (Daniel).** After changing
`PermitRootLogin` to `no` in `/etc/ssh/sshd_config`, root could
still log in over SSH. The config file was correct, but sshd only
reads its settings when it starts, so nothing changed until the
service was restarted with `systemctl restart sshd`. The lesson:
after changing a service's config file, restart the service. The
setup script now does this automatically.

## 9. Technologies Used

- CentOS Stream
- Apache HTTP Server
- Bash
- systemd and cron
- firewalld
- SELinux
- Linux users, groups and permissions
- Git and GitHub
