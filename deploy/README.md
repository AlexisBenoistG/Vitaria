# Déploiement — ce qu'il reste à faire manuellement

Les workflows GitHub Actions (`.github/workflows/deploy.yml`) sont prêts, mais ils ne peuvent rien déployer tant que les étapes suivantes n'ont pas été faites à la main, une fois par environnement (dev, préprod, prod).

## 1. Créer les serveurs

Chez OVHcloud (ou Hetzner) : un VPS par environnement (Ubuntu 22.04, VPS-2 conseillé pour prod/préprod, VPS-1 suffit pour dev). Trois serveurs séparés = pas de risque qu'un test en dev fasse tomber la prod.

Sur chaque serveur :

```bash
curl -fsSL https://get.docker.com | sh
mkdir -p /opt/vytaria
```

Copier `deploy/docker-compose.yml` **et** `deploy/Caddyfile` (ce dossier) dans `/opt/vytaria/` sur le serveur, puis créer `/opt/vytaria/.env` à partir de `deploy/.env.example` en remplissant de vrais secrets (différents par environnement) et le bon `DOMAIN`.

Avant de démarrer : le nom de domaine (acheté séparément, chez OVH ou ailleurs — un VPS n'inclut pas de domaine) doit déjà avoir un enregistrement DNS de type A qui pointe vers l'IP du VPS. Prévoir un sous-domaine par environnement, ex : `api-dev.tondomaine.com`, `api-preprod.tondomaine.com`, `api.tondomaine.com`. Ouvrir aussi les ports 80 et 443 dans le firewall du VPS si tu en as configuré un (le port 3000 du backend n'a lui plus besoin d'être ouvert publiquement, Caddy s'en charge).

Premier démarrage manuel sur le serveur :

```bash
cd /opt/vytaria
docker compose pull
docker compose up -d
docker compose exec backend npx prisma migrate deploy
```

## 2. Créer un utilisateur SSH dédié au déploiement

Sur chaque serveur, un utilisateur avec juste les droits nécessaires (accès à `/opt/vytaria` et au groupe `docker`), avec une clé SSH dédiée (pas ta clé perso). C'est cette clé qui ira dans les secrets GitHub.

## 3. Configurer les "Environments" GitHub

Dans le repo GitHub → Settings → Environments, créer 3 environnements : `dev`, `preprod`, `prod`.

Pour chacun, ajouter les secrets :
- `SSH_HOST` — IP du serveur
- `SSH_USER` — l'utilisateur créé à l'étape 2
- `SSH_PRIVATE_KEY` — la clé privée correspondante

Pour `prod` spécifiquement : activer "Required reviewers" dans les règles de protection de l'environnement, pour qu'un déploiement en prod nécessite une validation manuelle avant de partir.

## 4. Vérifier le mapping branche → environnement

Le workflow déploie selon la branche poussée :
- `develop` → environnement `dev`
- `staging` → environnement `preprod`
- `main` → environnement `prod`

Si ces branches n'existent pas encore dans le repo, les créer (`git checkout -b develop && git push -u origin develop`, etc.).

## 5. Registre d'images Docker

Le workflow pousse l'image sur `ghcr.io` (GitHub Container Registry), inclus gratuitement avec GitHub, aucune configuration supplémentaire n'est nécessaire — le `GITHUB_TOKEN` intégré au workflow suffit à publier et à tirer l'image.

Une fois ces 5 étapes faites une première fois, chaque `git push` sur `develop`/`staging`/`main` déclenche automatiquement build + déploiement de l'environnement correspondant.

## Postgres sur le VPS

Pas de manip particulière : `deploy/docker-compose.yml` fait tourner Postgres exactement comme en local (même image, même conteneur), juste sur le serveur au lieu de ton poste. Les données vivent dans le volume Docker `pgdata`, qui survit aux redémarrages et aux mises à jour du backend.

Deux précautions en plus du local :
- Le backup automatique quotidien du VPS (inclus par défaut chez OVHcloud) sauvegarde tout le disque, y compris ce volume — mais ça ne permet pas de restaurer une seule table facilement.
- Pour un vrai backup de base de données, ajouter un cron qui fait un `pg_dump` régulier (ex : `docker compose exec -T postgres pg_dump -U vytaria vytaria > backup.sql`) et l'envoie ailleurs (Object Storage OVH, par exemple). Pas urgent en dev, important en prod dès qu'il y a des vraies données utilisateurs.

## SSL

Caddy (ajouté dans `deploy/docker-compose.yml`) gère tout seul : au premier démarrage, il contacte Let's Encrypt, obtient un certificat pour le `DOMAIN` défini dans `.env`, le sert en HTTPS sur le port 443, et le renouvelle automatiquement avant expiration. Aucune commande à lancer, aucun certificat à gérer à la main — la seule condition est que le DNS du sous-domaine pointe déjà vers l'IP du VPS et que le port 443 soit ouvert, sinon Let's Encrypt ne peut pas valider le domaine.

Une fois Caddy démarré, l'API est accessible en `https://<DOMAIN>/api`, plus besoin d'appeler le backend directement sur le port 3000.
