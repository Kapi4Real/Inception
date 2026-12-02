# Inception — comprendre le code pour la correction

Cette fiche suit les fichiers du projet et explique le rôle de chacun avec les points à savoir présenter.

## Architecture

```text
Internet/navigateur
       |
       | HTTPS :443 (seul port publié)
       v
    NGINX  -- FastCGI :9000 -->  WordPress + PHP-FPM
                                     |
                                     | MySQL :3306 (réseau interne)
                                     v
                                  MariaDB

Données persistantes : /home/<login>/data/{wordpress,mariadb}
```

## Racine du dépôt

### `Makefile`

Le Makefile offre une interface simple à Compose :

- `setup` prépare les dossiers de données et crée `srcs/.env` depuis le modèle si nécessaire.
- `check-env` vérifie les variables et refuse les mots de passe de démonstration ainsi qu’un login WordPress contenant `admin`.
- `up` valide la configuration, construit les images et démarre les services en arrière-plan.
- `ps`, `logs`, `stop`, `down` servent à observer et gérer la stack.
- `fclean` retire aussi les volumes Compose ; les dossiers hôtes indiqués par `USER_DATA_PATH` restent présents.

Le Makefile choisit `docker compose` si le plugin Compose V2 est disponible, sinon essaie `docker-compose`. Il utilise `sudo` lorsque l’utilisateur n’a pas accès au daemon Docker.

### `setup.sh`

Crée `$HOME/data/mariadb` et `$HOME/data/wordpress`, copie le modèle `.env` si aucun `.env` n’existe, puis ajuste `USER_DATA_PATH`, `DOMAIN_NAME` et `WP_URL` au compte de la VM. Avec `--check-env`, il vérifie les variables requises, les mots de passe non remplacés et le nom administrateur.

## `srcs/docker-compose.yml`

Il décrit trois services, le réseau `inception` et deux volumes persistants.

- **mariadb** : construit depuis `srcs/mariadb`, reçoit le nom de base et les identifiants via l’environnement, et monte `mariadb_data` sur `/var/lib/mysql`.
- **wordpress** : construit depuis `srcs/wordpress`, reçoit les variables DB et WordPress, et partage `wordpress_data` sur `/var/www/html`.
- **nginx** : construit depuis `srcs/nginx`, reçoit le domaine et monte les fichiers WordPress en lecture seule.
- **Ports** : seul NGINX publie `443:443`. Les ports `9000` et `3306` restent internes au réseau Docker.
- **Volumes** : le nom Docker est configuré avec un bind vers `${USER_DATA_PATH}/mariadb` ou `${USER_DATA_PATH}/wordpress`. C’est pourquoi les données sont sous `/home/<login>/data` sur la VM.

`depends_on` fixe un ordre de démarrage, mais n’attend pas la disponibilité applicative de MariaDB ; les tentatives de connexion sont gérées dans le script WordPress.

## NGINX — `srcs/nginx/`

### Dockerfile

Part de `debian:bookworm`, installe NGINX et les outils nécessaires, copie la configuration modèle et le script d’initialisation. `CMD` lance ce script au premier plan du conteneur.

### `conf/nginx.conf`

- Écoute sur 443 avec TLS 1.2 et 1.3.
- Utilise le domaine injecté dans `server_name` et sert `/var/www/html`.
- Les fichiers PHP sont transmis à `wordpress:9000` avec FastCGI.
- Les routes WordPress retombent sur `index.php`.

### `tools/init.sh`

Vérifie le domaine, génère un certificat auto-signé avec OpenSSL, remplace `${DOMAIN_NAME}` dans le modèle avec `envsubst`, puis exécute `nginx -g 'daemon off;'`. `exec` remplace le shell par NGINX, qui reste le processus principal du conteneur.

## MariaDB — `srcs/mariadb/`

### Dockerfile

Part de Debian, installe MariaDB, copie la configuration réseau et le script d’initialisation. L’image contient le serveur de base de données, pas NGINX.

### `conf/99-bind.cnf`

Configure MariaDB pour écouter sur l’interface du conteneur afin que WordPress puisse la joindre sur le réseau privé.

### `tools/init.sh`

1. Vérifie que les variables de base et mots de passe existent.
2. Initialise le répertoire de données uniquement s’il ne contient pas déjà une base.
3. Crée/actualise la base, l’utilisateur WordPress et ses privilèges depuis les variables.
4. Lance `mariadbd` au premier plan avec `exec`.

Le test de répertoire permet de garder les données d’une exécution à l’autre. Le script échoue explicitement si une variable indispensable manque.

## WordPress — `srcs/wordpress/`

### Dockerfile

Part de Debian, installe PHP-FPM et ses extensions, configure FPM sur le port interne 9000, installe WP-CLI et copie le script d’initialisation. Il ne contient pas NGINX.

### `tools/init.sh`

1. Valide les variables nécessaires et refuse un nom administrateur contenant `admin`.
2. Attend MariaDB en réessayant un nombre limité de fois.
3. Télécharge WordPress si nécessaire, crée `wp-config.php` et remet ses paramètres DB en phase avec `.env` à chaque démarrage ; cela couvre les volumes WordPress persistants avec d’anciens identifiants.
4. Installe le site seulement s’il ne l’est pas déjà.
5. Donne les fichiers à `www-data`, puis lance `php-fpm8.2 -F` au premier plan.

L’installation conditionnelle évite de réinstaller WordPress à chaque démarrage et le volume conserve les fichiers/configurations du site.

## Configuration et secrets

- `srcs/.env.example` est un modèle sans secrets réels.
- `srcs/.env` contient les valeurs locales : mots de passe DB, mot de passe root DB et compte WordPress. Il ne doit pas être commité.
- Le fichier `.env` est utilisé par Compose ; Compose injecte seulement les variables demandées par chaque service.
- Ne pas afficher ni copier les mots de passe durant l’explication. Si un identifiant a été exposé, le remplacer.

## Expliquer une requête de bout en bout

1. Le navigateur résout `<login>.42.fr` vers l’adresse de la VM et se connecte en HTTPS sur 443.
2. NGINX termine TLS et sert directement les fichiers statiques.
3. Pour une page PHP, NGINX passe le script à PHP-FPM dans `wordpress` via FastCGI.
4. WordPress utilise le nom DNS `mariadb` sur le réseau Compose pour interroger la base.
5. Les fichiers WordPress et la base sont écrits dans leurs volumes persistants, reliés aux dossiers sous `/home/<login>/data`.

## À retenir pour la correction

- Savoir montrer un Dockerfile, une configuration et un script pour chaque service.
- Savoir justifier la séparation des services, le réseau privé, le seul port publié et les volumes.
- Savoir expliquer pourquoi `exec`/le mode premier plan est utilisé : le processus du service reste PID principal du conteneur et Docker peut suivre son état.
- Savoir montrer que le site est installé, que la modification persiste après redémarrage, et que le dépôt ne contient pas de secrets.
