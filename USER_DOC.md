# Utiliser Inception sur la VM

## Préparer et lancer

Depuis la racine du dépôt, avec ton compte 42 :

```sh
make setup
```

La préparation crée `srcs/.env`, règle le domaine à partir de ton identifiant et crée les dossiers de données sous `$HOME/data`. Remplace les valeurs de mot de passe d’exemple dans `srcs/.env`, puis démarre la stack :

```sh
make
```

Le lancement construit les images et démarre NGINX, WordPress et MariaDB. Ouvre `https://<login>.42.fr`. Si le domaine ne résout pas dans la VM, ajoute `127.0.0.1 <login>.42.fr` à `/etc/hosts`.

`srcs/.env` est ignoré par Git et doit rester local. Ne mets pas les mots de passe dans les fichiers suivis par Git.

## Commandes utiles

```sh
make ps
make logs
make stop
make down
```

Les commandes Compose directes doivent préciser le fichier et l’environnement :

```sh
docker-compose --env-file srcs/.env -f srcs/docker-compose.yml ps
docker-compose --env-file srcs/.env -f srcs/docker-compose.yml logs
```

Pour ouvrir un shell de diagnostic dans WordPress :

```sh
docker-compose --env-file srcs/.env -f srcs/docker-compose.yml exec wordpress sh
```

Pour MariaDB, connecte-toi avec le client du service et les valeurs `DB_USER` et `DB_NAME` de `srcs/.env`. Saisis le mot de passe à l’invite au lieu de l’écrire dans une commande.

## Données et persistance

- MariaDB stocke la base sous `$HOME/data/mariadb`.
- WordPress stocke les fichiers du site sous `$HOME/data/wordpress`.
- `make down` retire les conteneurs et le réseau sans supprimer ces dossiers.
- `make fclean` retire également les volumes Docker nommés ; les fichiers de données hôtes restent sous `$HOME/data`.

Après un redémarrage de la VM, lance `make` puis vérifie que le site et les modifications WordPress sont toujours présents.
