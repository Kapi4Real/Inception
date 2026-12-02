# Developer documentation

## Prerequisites

Use the required Linux virtual machine with Docker Engine, Docker Compose, GNU Make, Bash, and OpenSSL. Run Docker commands with a user that has permission to access the Docker daemon, or use the configured sudo fallback in the Makefile.

## Fresh setup

1. Clone this repository and enter the directory containing the Makefile.
2. Run `make setup`. `setup.sh` creates `srcs/.env` from `srcs/.env.example`, sets the VM login domain and data path, creates password files in `secrets/`, and prepares `/home/<login>/data/{mariadb,wordpress}`.
3. Review non-secret values in `srcs/.env`. Passwords belong in the ignored files under `secrets/`, not in `.env` or source files.
4. Run `make` to validate configuration, build the three custom images, and start the Compose stack.

The secret files and `srcs/.env` are intentionally ignored by Git. On a fresh clone they are generated locally by setup. Existing files are retained so that a developer's local credentials remain stable.

## Make targets

- `make setup`: prepare local environment and data directories.
- `make check-env`: validate required variables, account names, and secret files.
- `make build`: build the service images.
- `make` / `make up`: build and start the stack in the background.
- `make ps` and `make logs`: inspect services and logs.
- `make stop`: stop containers without removing them.
- `make down` / `make clean`: remove containers and network, keeping volumes.
- `make fclean`: remove containers, network, and named volumes; persistent application data is deleted.
- `make re`: recreate and start the stack.

The Compose file is `srcs/docker-compose.yml`. Each service's Dockerfile and configuration are in `srcs/mariadb/`, `srcs/wordpress/`, or `srcs/nginx/`.

## Persistence and networking

The named volumes `mariadb_data` and `wordpress_data` persist data in `/home/<login>/data/mariadb` and `/home/<login>/data/wordpress`. The `inception` bridge network provides private service-to-service communication. Only NGINX publishes a host port: 443.

For debugging, use `make ps`, `make logs`, or `docker compose --env-file srcs/.env -f srcs/docker-compose.yml config`. Do not publish `.env` or the secret files. If credentials were committed in an earlier revision, rotate them before using this repository for evaluation.
