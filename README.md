# Backstage-Entwicklungsumgebung

## Architektur

- **Microsandbox `backstage-devenv`** mit `ghcr.io/cachix/devenv/devenv:latest`
- **devenv/Nix** für Docker und native Build-Werkzeuge
- **Vite+ 1.11.1** als lokale Toolchain und `vp`-Einstiegspunkt
- **Node.js 26.15.1**, über `.node-version` von Vite+ provisioniert
- **Backstage** in `portal/` (Yarn-Workspaces; Yarn läuft über `vp`)
- **Backend als verschachtelter Docker-Container**, Port `7007`
- **React-SPA** auf Port `3000`, Produktions-Deployment als Cloudflare-Worker-Static-Assets mit SPA-Fallback
- **SQLite** im Docker-Volume `portal_backstage-data`; **Lunr** als eingebaute Suchmaschine für die Entwicklung

## Tägliche Nutzung

```sh
./scripts/devenv-up.sh
./scripts/devenv-shell.sh
```

In der Shell:

```sh
cd portal
vp install                 # nur nach Dependency-Änderungen nötig
vp run start               # baut/startet das Backend und startet die SPA
```

Alternativ in zwei Shells:

```sh
vp run dev:backend         # TypeScript + Backend-Bundle + Docker-Container
vp run dev:frontend        # Backstage-Devserver auf 0.0.0.0:3000
```

Vom Host geht auch:

```sh
./scripts/vp.sh run build:frontend
./scripts/vp.sh run backend:image
```

- Frontend: <http://localhost:3000>
- Backend: <http://localhost:7007>
- Login: **Keycloak OIDC**, Realm `0x84-ch`, Client `backstage`. Die Client-Ressource liegt unter `../k3s/keycloak/operator/intra-realm/clients/backstage.yaml`; das Frontend-Modul unter `packages/app/src/modules/auth/`. Ausschließlich `http://localhost:3000` verwenden, nicht `127.0.0.1` – CORS und OIDC-Origin sind exakt auf localhost konfiguriert. Direkte API-Aufrufe ohne Session liefern erwartungsgemäß `401`.

Backend-Container verwalten:

```sh
./scripts/devenv-shell.sh
cd portal
docker compose logs -f backend
docker compose restart backend
docker compose down        # Volume bleibt erhalten
```

## Builds und Cloudflare Workers

```sh
vp run build:frontend      # Output: packages/app/dist
vp run backend:image       # Node-26-Backend-Image
vp run preview:frontend    # Wrangler-Preview
vp exec wrangler deploy --dry-run
```

Für ein echtes Deployment müssen Frontend, Backend und CORS auf die öffentlichen URLs eingestellt sein. Das Backend muss vom Browser per HTTPS erreichbar sein; der Worker dient aktuell nur die statische SPA aus und ist kein Backend-Proxy.

```sh
export BACKSTAGE_APP_BASE_URL=https://backstage.example.com
export BACKSTAGE_BACKEND_BASE_URL=https://backstage-api.example.com
export BACKSTAGE_CORS_ORIGIN=https://backstage.example.com
vp exec wrangler login     # alternativ CLOUDFLARE_API_TOKEN setzen
vp run deploy:frontend
```

Die Backend-Umgebungswerte werden über `portal/.env` an `compose.yaml` übergeben; Vorlage: `portal/.env.example`. Die Datei enthält das vom Keycloak-Operator erzeugte Client-Secret aus `keycloak/backstage-keycloak-client` und ein separates, zufälliges `BACKSTAGE_AUTH_SESSION_SECRET`. Secrets nicht committen. Für eine neue lokale Umgebung müssen beide Werte aus dem Cluster-Secret bzw. neu generiert gesetzt werden.

Der lokale Backend-Container nutzt `network_mode: host`, weil die interne Keycloak-Zone IPv6-only ist und die verschachtelte Docker-Bridge nur IPv4 hat. Er lauscht dadurch direkt auf Port 7007 der Microsandbox.

## Sandbox- und Speicher-Hinweise

- `node_modules` liegt als `/var/lib/backstage/node_modules` auf der ausführbaren Sandbox-Disk und ist in `portal/` verlinkt. Grund: native Binaries können auf dem virtiofs-Host-Mount nicht ausgeführt werden. Der Ordnername muss `node_modules` bleiben, damit Nodes realpath-basierte Modulauflösung funktioniert.
- Die SQLite-Dateien liegen plugin-getrennt unter `/var/lib/backstage/data` im Backend-Volume.
- `msb stop backstage-devenv` und anschließend `./scripts/devenv-up.sh` erhalten die Sandbox-Disk. Das Skript startet auch den Docker-Entrypoint wieder; ein Frontend-Devserver-Job muss danach neu gestartet werden.
- `msb rm -f backstage-devenv` löscht dagegen auch `node_modules`, Docker-Images, Container und SQLite-Volume. Source, Lockfiles, `.env` und Build-Outputs im Host-Mount bleiben erhalten.
- Microsandbox 0.8.4 kann das Devenv-Image direkt fehlerhaft importieren (`Invalid gzip header`). Falls das lokal normalisierte Image fehlt, führt `./scripts/bootstrap-devenv-image.sh` den Docker-Umweg erneut aus.

## Vor Produktionsbetrieb

SQLite und der speicherinterne Lunr-Index sind für diese einzelne Entwicklungsinstanz gedacht. Für einen skalierten Produktionsbetrieb PostgreSQL und eine produktive Suchmaschine einplanen, Beispiel-Catalog-Daten entfernen und Keycloak-User/Gruppen als Catalog-Entities provisionieren. Danach `dangerouslyAllowSignInWithoutUserInCatalog` entfernen. Für öffentliche Frontend-/Backend-URLs müssen außerdem die exakten produktiven OIDC-Callback-, Web-Origin- und Logout-Werte am Keycloak-Client ergänzt werden. Turso ist entsprechend der aktuellen Entscheidung noch nicht eingerichtet.
