# Unix Final Project

## 1. Project Description

This project consists of a GNU/Linux-based web hosting system
for a school club.

A CentOS machine hosts the club website using Apache.
Different user accounts have different permissions, allowing
authorized members to edit the website while other users
can only access it through a browser.

The system also includes automated Bash scripts for backups,
member account creation, and website monitoring.

## 2. Team Members and Responsibilities

Daniel Corcuera: User accounts, groups, permissions, firewall and SSH security |
Giuliano Di Fulvio: Apache installation, website creation, service management and scheduling
Gianluca Zambito: Bash scripts, GitHub repository and documentation

## 3. Project Features

- Apache web server hosting the club website.
- Multiple Linux user accounts with different permissions.
- A dedicated webteam group for website editors.
- SSH security configuration.
- SELinux enabled in enforcing mode.
- Automated website backups.
- Automated club member account creation.
- Automatic Apache service recovery.
- Scheduled tasks using cron.

## 5. Scripts

### Backup Script

File: scripts/backup.sh

Creates a compressed backup of the website directory.
Backups are stored in /var/backups/club-website.
Each backup has a date and time in its filename.

Run:

    sudo ./scripts/backup.sh

### Create USers Script

File: scripts/create_users.sh

Creates a new Linux user, adds them to the webteam group,
generates a temporary password and forces them to change
their password at their first login.

Run:

    sudo ./scripts/add-member.sh username

### Website Monitoring Script

File: scripts/site-check.sh

Checks whether the Apache service is running.
If Apache is stopped, the script attempts to restart it
and records the result in a log file.

Run:

    sudo ./scripts/site-check.sh

## 6. Scheduled Tasks

The scripts are scheduled using cron:

Website backup: Every day at 2:00 AM
Website monitoring: Every 10 minutes

The cron configuration is managed by Person 2.

## 7. Installation

For complete installation instructions, see INSTALL.md.

## 8. Technologies Used

- CentOS Linux
- Apache HTTP Server
- Bash
- Git and GitHub
- systemd
- cron
- SELinux
- Linux user and group permissions