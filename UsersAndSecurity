# Part 1: Users and Security

su -

groupadd webteam

useradd jason
useradd lucia
useradd guest

passwd jason
passwd lucia
passwd guest

gpasswd -a jason webteam
gpasswd -a lucia webteam

groups jason
groups lucia
groups guest

vi /etc/ssh/sshd_config

# Type /PermitRootLogin and press Enter
# Change the line to: PermitRootLogin no   (remove any # at the start)
# Press Esc, type :wq and press Enter

systemctl restart sshd

# After Person 2 installs Apache, lock the website folder

chgrp -R webteam /var/www/html
chmod -R 775 /var/www/html

#Testing: 

su - guest
touch /var/www/html/test.txt     # should say Permission denied
exit

su - lucia
touch /var/www/html/test.txt     # should work
exit


## CentOS vs Ubuntu

We looked at CentOS Stream and Ubuntu Server for this project.

CentOS Stream
- Good: it's free and based on Red Hat, which a lot of companies use. It also has SELinux for security, 
  and it's what we used in class so we already knew the commands.
- Not as good: it gets updates pretty often so it's not as stable as some other versions, and there's less help online compared to Ubuntu.

Ubuntu Server
- Good: it's really popular so there's tons of tutorials, and the LTS versions get updates for 5 years. It's also pretty easy to use.
- Not as good: it uses apt instead of dnf, so a lot of commands are different from what we learned, and it's not as close to Red Hat.

We went with CentOS because we already learned it in class and it has good security built in. 
Ubuntu probably would have worked too, but we would have had to relearn a bunch of stuff.

# PROBLEMS/DIFFICULTIES I HAD

Throughout the testing phase of the commands, I ran into multiple problems but the main one was with blocking root from logging in through SSH. 
I opened the sshd_config file with vi, changed the line to "PermitRootLogin no" and saved it. 
I thought that was all I had to do, but when I tested it I could still log in as root over SSH, so it looked like my change didn't work.

I checked the file again and the line was right, so I was confused at first. 
Then I found out that SSH only reads its settings when it starts, so editing the file doesn't change anything until the service is restarted. 
I ran "systemctl restart sshd" and tested again, and this time root got blocked like it was supposed to.

From this I learned that when you change a service's config file, you have to restart the service for the changes to actually work. 
I added the restart command to the INSTALL file right after the vi step so nobody else makes the same mistake.
