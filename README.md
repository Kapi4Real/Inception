*This project has been created as part of the 42 curriculum by ccouton.*

# Inception

## Description

Inception builds a small WordPress infrastructure with Docker Compose. It contains three services, each in its own container:

- **NGINX** is the only public entry point and serves HTTPS on port 443.
- **WordPress with PHP-FPM** runs the application without a web server.
- **MariaDB** stores the WordPress database.

The services communicate over a private Docker bridge network. Two named volumes persist the database and WordPress files under `/home/<login>/data` on the host. The project builds its own service images from Debian; it does not use ready-made WordPress, NGINX, or MariaDB images.

### Main design choices

- Debian is used as the base for the three custom images.
- NGINX terminates TLS and forwards PHP requests to PHP-FPM.
- MariaDB is reachable only from the private project network.
- Docker Compose secrets keep database and WordPress passwords out of the Compose environment. `make setup` creates local secret files which Git ignores.
- Named volumes use Docker's local driver to keep persistent data in the required host data directory.

### Key comparisons

- **Virtual machines vs Docker:** a virtual machine runs a separate operating system kernel; containers share the host kernel and isolate processes, so they use fewer resources. This project itself must be run inside a virtual machine for evaluation.
- **Secrets vs environment variables:** environment variables are convenient for non-sensitive configuration, but can be visible in process/container metadata. Compose secrets expose password files to only the services that need them.
- **Docker network vs host network:** the private bridge network gives services DNS-based communication and isolation. Host networking would expose services directly on the host and is not used.
- **Docker volumes vs bind mounts:** named volumes are managed through Docker and survive container replacement. Bind mounts map an arbitrary host path directly into a container. Here, named volumes use the local driver to place their data in the required host directory.

## Instructions

Run this project in the required Linux virtual machine with Docker Engine, Docker Compose, GNU Make, Bash, and OpenSSL installed.

1. Clone the repository and enter its root directory.
2. Run `make setup`. This creates `srcs/.env`, the host data directories, and local password files under `secrets/`.
3. Edit `srcs/.env` to confirm non-secret settings such as the WordPress title and account names. Do not put passwords in this file.
4. Run `make`. The Makefile validates configuration, builds the images, and starts the services.
5. Map `<login>.42.fr` to the VM's local IP address in the VM's hosts file, then open `https://<login>.42.fr/`. The generated TLS certificate is self-signed, so the browser will show a certificate warning.

Useful commands: `make ps`, `make logs`, `make stop`, `make down`, `make re`. `make fclean` also removes Docker volumes and therefore deletes the database and WordPress files stored in those volumes.

## Resources

- [Docker documentation](https://docs.docker.com/)
- [Docker Compose documentation](https://docs.docker.com/compose/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [WordPress documentation](https://wordpress.org/documentation/)
- [WP-CLI documentation](https://developer.wordpress.org/cli/commands/)
- [MariaDB documentation](https://mariadb.com/kb/en/documentation/)

AI assistance was used to compare the implementation with the project subject, identify mismatches, and help update the startup scripts and documentation. The project author remains responsible for understanding, reviewing, and validating the submitted work.

## Project description

The `srcs/` directory contains the Compose configuration and the three service build contexts. Each service has its own Dockerfile and startup/configuration files. `setup.sh` prepares local configuration, secret files, and persistent host directories; the Makefile provides the project commands.

The mandatory stack is NGINX, WordPress with PHP-FPM, and MariaDB. No bonus service is included.
