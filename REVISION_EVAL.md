# Inception — fiche de révision pour la correction

Fiche courte organisée selon les étapes de la grille de correction 42. La grille peut évoluer : suivre le sujet fourni avec le projet et les demandes de l’évaluateur.

## 1. Avant le lancement

- La correction porte sur le dépôt Git cloné par l’évaluateur : vérifier que les bons fichiers sont poussés.
- `Makefile` est à la racine ; les fichiers de configuration des services sont dans `srcs/`.
- Les identifiants réels sont dans `srcs/.env` créé localement depuis `srcs/.env.example`. Ne jamais pousser `.env`, une clé privée, ni des mots de passe dans le dépôt.
- Vérifier les scripts, Dockerfiles et Compose ensemble : pas de `network: host`, `links`, `--link`, service lancé en arrière-plan, ni boucle infinie artificielle.
- Le Makefile lance la stack avec Compose. Savoir expliquer les cibles principales : `make`, `make ps`, `make logs`, `make stop`, `make down`.

## 2. Vue d’ensemble à expliquer simplement

Le projet lance trois conteneurs construits par nos Dockerfiles :

```text
Navigateur -- HTTPS :443 --> NGINX -- FastCGI :9000 --> WordPress/PHP-FPM
                                      WordPress -- MySQL :3306 --> MariaDB
```

Compose crée un réseau privé où les services se trouvent par leur nom (`wordpress`, `mariadb`). Seul NGINX publie un port sur l’hôte : `443`. Les données MariaDB et WordPress persistent dans les dossiers sous `/home/<login>/data/`, même si les conteneurs sont recréés.

- **Image** : modèle construit depuis un Dockerfile.
- **Conteneur** : instance lancée d’une image, isolée avec son processus et sa configuration.
- **Compose** : décrit et orchestre plusieurs services, leur réseau, leurs variables, ports et volumes.
- **Docker vs VM** : un conteneur partage le noyau de l’hôte et isole surtout les processus ; une VM émule une machine avec son propre système invité. Les conteneurs sont généralement plus légers.

## 3. Contrôles de la partie obligatoire

### NGINX et TLS

- Ouvrir `https://<login>.42.fr` : le site WordPress configuré doit apparaître, sans écran d’installation.
- Le certificat est auto-signé : l’avertissement du navigateur est normal en environnement de test.
- Le serveur accepte TLS 1.2/1.3. HTTP/80 ne doit pas servir le site ; seul le port 443 est publié.
- NGINX sert les fichiers et transmet les requêtes PHP à WordPress-FPM via FastCGI.

### WordPress et données

- WordPress est installé automatiquement au démarrage si nécessaire.
- Le service tourne avec PHP-FPM, sans serveur NGINX dans son image.
- Se connecter au tableau de bord, modifier une page et vérifier le résultat public. Si la grille le demande, publier un commentaire.
- Le nom de l’administrateur ne doit pas contenir `admin` (majuscules/minuscules incluses).
- Les fichiers du site sont persistants sous `/home/<login>/data/wordpress`.

### MariaDB et données

- La base est initialisée avec les variables d’environnement et l’utilisateur WordPress reçoit les droits sur sa base.
- MariaDB n’est accessible que sur le réseau Docker, pas par un port publié sur l’hôte.
- Les données persistent sous `/home/<login>/data/mariadb`.
- Savoir montrer que la base existe et expliquer comment s’y connecter sans afficher le mot de passe dans une commande.

### Réseau et persistance

- Vérifier le réseau Compose : les services communiquent par leurs noms, sans réseau `host` ni `links`.
- Après modification d’une page, redémarrer la VM, relancer le projet et vérifier que le site et la modification sont toujours là.
- `make down` retire les conteneurs et le réseau ; les données hôtes restent. `make fclean` retire les volumes Compose mais, dans cette configuration, les dossiers de données hôtes restent aussi.

## 4. Commandes de démonstration

Depuis la racine du dépôt :

```sh
make
make ps
make logs
make stop
make
```

Pour le navigateur, utiliser `https://<login>.42.fr`. Si le nom ne résout pas dans la VM, vérifier `/etc/hosts` :

```text
127.0.0.1 <login>.42.fr
```

Pour une commande Compose directe, ce projet utilise :

```sh
docker compose --env-file srcs/.env -f srcs/docker-compose.yml ps
```

## 5. Questions fréquentes — réponses courtes

**Pourquoi trois services ?** Chaque rôle a son environnement et son cycle de vie : serveur web, application PHP, base de données.

**Pourquoi un réseau privé ?** Il permet les échanges entre services par nom sans exposer MariaDB ou PHP-FPM à l’hôte.

**Pourquoi un volume ?** Les données survivent au remplacement d’un conteneur ; le conteneur peut être recréé depuis l’image.

**Pourquoi NGINX devant PHP-FPM ?** NGINX gère HTTPS et les requêtes HTTP ; PHP-FPM exécute le code PHP. Ils communiquent en FastCGI.

**Pourquoi un certificat auto-signé ?** Il chiffre la connexion pour le projet de démonstration, mais n’est pas signé par une autorité de confiance publique.

**Que fait `depends_on` ?** Il ordonne le démarrage des services Compose, mais ne garantit pas à lui seul que MariaDB accepte déjà les connexions. Le script WordPress réessaie donc la connexion avec une limite.

## Référence

Grille de correction Inception : [42 Evaluation Sheets — Inception](https://42evals.slddl.ovh/Cursus/Inception/). Le sujet officiel du dépôt reste la référence si un critère diffère.
