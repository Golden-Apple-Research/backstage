# [Backstage](https://backstage.io)

This is your newly scaffolded Backstage App, Good Luck!

To start the app, configure Keycloak OIDC and run:

```sh
yarn install
cp .env.example .env
# Fill BACKSTAGE_OIDC_CLIENT_SECRET and BACKSTAGE_AUTH_SESSION_SECRET in .env.
yarn start
```

The Keycloak client must allow the configured OIDC callback URL. Production
uses `https://backstage-0x84-ch.vercel.app/api/auth/oidc/handler/frame` by
default; set `BACKSTAGE_OIDC_CALLBACK_URL` when deploying another public URL.

Production containers use an already migrated Postgres schema and skip startup
migrations to avoid migration-lock races between concurrently starting Vercel
instances. When a backend dependency introduces a schema migration, apply it
in a controlled one-off run before deploying the application containers; do not
enable startup migrations concurrently in multiple replicas.
