# Vytaria

Application qui aide les utilisateurs à sortir de chez eux en découvrant des activités adaptées à leurs envies, leur localisation et leur budget (sport, culture, nature, loisirs, événements). Les activités viennent de structures vérifiées, de mairies, de professionnels ou de particuliers. Si une activité est payante, l'utilisateur est redirigé vers le site de l'organisateur pour la réservation/le paiement.

Cibles : site web + application mobile Android + iOS.

> Pour le contexte projet complet (décisions produit/infra) destiné aux assistants IA (Claude Code, Cowork...), voir [`CLAUDE.md`](./CLAUDE.md).

## Stack

- **Backend** (`backend/`) : NestJS + Prisma (adapter `@prisma/adapter-pg`) + PostgreSQL. Auth JWT (access + refresh), notifications push Firebase, emails via nodemailer. API préfixée en `/api`.
- **Mobile & Web** (`mobile/`) : Flutter, une seule base de code pour Android, iOS et Web.

## Lancer en local

```bash
cp backend/.env.example backend/.env   # puis remplir les secrets
docker compose up --build              # backend + Postgres
```

Backend disponible sur `http://localhost:3000/api`.

Pour le mobile :

```bash
cd mobile
flutter pub get
flutter run            # Android/iOS
flutter run -d chrome   # Web
```

## CI/CD

- `.github/workflows/ci.yml` — lint + tests (backend et mobile) sur chaque push/PR.
- `.github/workflows/deploy.yml` — build de l'image Docker + déploiement, déclenché par branche (`develop` → dev, `staging` → préprod, `main` → prod).
- `deploy/` — ce qu'il reste à configurer manuellement pour que le déploiement fonctionne (serveurs, secrets GitHub...).

## Structure du repo

```text
backend/    API NestJS + Prisma
mobile/     App Flutter (Android, iOS, Web)
chats/      Historique des échanges de conception
deploy/     Templates de déploiement serveur
```
