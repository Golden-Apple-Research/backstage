# Backstage Portal

Die vollständige Entwicklungsanleitung steht in [`../README.md`](../README.md).

Wichtige Kommandos innerhalb der Devenv-Shell:

```sh
vp install
vp run start
vp run build:frontend
vp run backend:image
vp exec wrangler deploy --dry-run
```

Vite+ ist die Projekt-Toolchain und der Kommando-Einstieg. Der Backstage-eigene Bundler bleibt über `backstage-cli` eingebunden, weil das Backstage-Frontend kein generisches Vite-Projekt ist. Yarn 4.13 verwaltet die von Backstage vorgegebenen Workspaces und wird über `vp` ausgeführt.
