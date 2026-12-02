# install apache
dnf install -y httpd

# start apache
systemctl start httpd

# start at boot
systemctl enable httpd

# copy the website
cp website/index.html /var/www/html/index.html

# open the firewall
firewall-cmd --permanent --add-service=http
firewall-cmd --reload

# show ip address
hostname -I

# check apache status
systemctl status httpd

# stop apache
systemctl stop httpd

# start apache again
systemctl start httpd

# restart apache
systemctl restart httpd

# read the logs
tail /var/log/httpd/access_log
tail /var/log/httpd/error_log

# see apache processes
ps aux | grep httpd

# auto restart setup
mkdir -p /etc/systemd/system/httpd.service.d
cp config/httpd-restart.conf /etc/systemd/system/httpd.service.d/restart.conf
systemctl daemon-reload
systemctl restart httpd

# kill apache
pkill -9 httpd

# wait 6 seconds
sleep 6

# check it came back
systemctl status httpd

# copy the scripts
cp scripts/backup.sh /usr/local/bin/backup.sh
cp scripts/add_member.sh /usr/local/bin/add_member.sh
cp scripts/site_check.sh /usr/local/bin/site_check.sh

# make scripts runnable
chmod +x /usr/local/bin/backup.sh
chmod +x /usr/local/bin/add_member.sh
chmod +x /usr/local/bin/site_check.sh

# test backup
/usr/local/bin/backup.sh
ls /backup

# test add member
/usr/local/bin/add_member.sh testuser

# test site check
systemctl stop httpd
/usr/local/bin/site_check.sh
systemctl status httpd

# start cron
systemctl start crond

# start cron at boot
systemctl enable crond

# load the schedule
crontab config/crontab.txt

# show the schedule
crontab -l
