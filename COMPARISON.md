# Comparison of Technical Solutions

For each major decision we compared two solutions and chose one.

| Decision | Options compared | Chosen |
|----------|------------------|--------|
| Operating system | CentOS Stream vs Ubuntu Server | CentOS Stream |
| Web server | Apache vs Nginx | Apache |
| Scripting language | Bash vs Python | Bash |

---

## 1. Operating System: CentOS Stream vs Ubuntu Server

Compared by Daniel Corcuera.

### CentOS Stream

**Advantages**

- Free, and based on Red Hat Enterprise Linux, which many companies use.
- SELinux is built in and enabled by default.
- It is what we used in class, so we already knew the commands (dnf, firewalld, systemctl).

**Disadvantages**

- Updates arrive often, so it is less stable than a long-term release.
- Less help online than Ubuntu.

### Ubuntu Server

**Advantages**

- Very popular, with many tutorials.
- LTS versions get updates for 5 years.
- Easy to use.

**Disadvantages**

- Uses apt instead of dnf, and ufw/AppArmor instead of firewalld/SELinux,
  so many commands differ from what we learned.
- Not as close to Red Hat.

### Final Decision

We chose CentOS Stream because we already learned it in class and it
has strong security built in. Ubuntu would also have worked, but we
would have had to relearn many commands.

---

## 2. Web Server: Apache vs Nginx

Compared by Giuliano Di Fulvio.

### Apache (httpd)

**Advantages**

- Available directly from the CentOS repositories as `httpd`.
- Ready for SELinux and firewalld out of the box on CentOS.
- Very well documented, with simple configuration for a static site.

**Disadvantages**

- Uses more memory than Nginx under heavy traffic.

### Nginx

**Advantages**

- Lightweight and very fast for static files.
- Handles many simultaneous visitors well.

**Disadvantages**

- Configuration syntax is less familiar to us.
- Its performance advantage does not matter for a small club website.

### Final Decision

We chose Apache. A club website gets little traffic, so Nginx's speed
advantage would not be noticeable, and Apache is the standard web
server on CentOS.

---

## 3. Scripting Language: Bash vs Python

Compared by Gianluca Zambito.


For this project, we needed a scripting language to automate
system administration tasks on our CentOS server.

We considered two possible solutions: Bash and Python.

### Bash

**Advantages**

- Already available on most GNU/Linux systems.
- Designed specifically for command-line operations.
- Easily interacts with Linux commands such as systemctl,
  tar, useradd and usermod.
- Does not require additional libraries for our scripts.
- Simple and efficient for basic system administration.

**Disadvantages**

- Harder to maintain for complex programs.
- Error handling can be less straightforward.
- Not as suitable for large applications.

### Python

**Advantages**

- Readable and easy to learn for beginners.
- Good error handling and debugging capabilities.
- Supports complex automation tasks.
- Provides many libraries for working with files,
  networks and system administration.
- Easier to maintain when projects become larger.

**Disadvantages**

- Requires Python to be installed.
- More code necessary for simple Linux operations.
- Some system administration tasks require additional
  modules or libraries.
- External commands may require additional programming
  through modules such as subprocess.

### Final Decision

We selected Bash for our project.

Our main objective was to automate basic Linux system
administration tasks on a CentOS server.

Our scripts mainly interact with existing Linux commands,
such as tar, systemctl, useradd and usermod.

Bash allows us to execute these commands directly without
needing additional programming libraries.

Python would also have been a valid solution, especially
if the project required more complex automation.

However, Bash was the more appropriate choice for the
scope and requirements of our project.