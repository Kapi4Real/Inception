# User documentation

## Services

- **NGINX:** HTTPS entry point on port 443; forwards PHP requests to WordPress.
- **WordPress/PHP-FPM:** website and administration application.
- **MariaDB:** WordPress database, available only on the private Docker network.

## Start and stop

From the repository root:

```sh
make setup   # first run only; creates local configuration and secrets
make         # build and start the services
make ps      # show service status
make logs    # follow service logs
make stop    # stop containers and keep them
make down    # remove containers and network; keep persistent data
```

`make fclean` removes Docker volumes. This deletes the persistent database and WordPress files.

## Website and administration

Add `<login>.42.fr` and the VM's IP address to the VM hosts file. Open `https://<login>.42.fr/` for the site and `https://<login>.42.fr/wp-admin/` for administration. NGINX creates a self-signed certificate, so the browser will report that it is not publicly trusted.

## Credentials

`make setup` creates password files under `secrets/`. The files are ignored by Git and mounted only into the services that need them. Keep them on the VM and do not commit them. The administrator login name is `WP_ADMIN` in `srcs/.env`; its password is in `secrets/wp_admin_password.txt`. A separate subscriber account is configured by `WP_USER`, with its password in `secrets/wp_user_password.txt`. Database passwords are in `secrets/db_password.txt` and `secrets/db_root_password.txt`.

The `.env` file contains non-secret settings and is also local. Do not share the secret files or publish their contents.

## Check service health

Run `make ps` and confirm all three services are running. If the site does not load, inspect `make logs`, verify the host mapping and domain in `srcs/.env`, and confirm Docker is running.
