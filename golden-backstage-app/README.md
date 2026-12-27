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

Production uses the publicly resolvable Keycloak metadata endpoint
`https://auth.0x84.ch/realms/0x84-ch/.well-known/openid-configuration`; the
internal `.intra` hostname is not resolvable from Vercel.

Production containers skip startup migrations by default to avoid migration-
lock races between concurrently starting Vercel instances. For a schema update,
set `BACKSTAGE_SKIP_STARTUP_MIGRATIONS=false` for one deliberate migration
deployment without promoting it. After its migrations finish, restore `true`
before deploying the normal application containers. Do not leave startup
migrations enabled for concurrent replicas.
