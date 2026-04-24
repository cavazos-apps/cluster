# cluster

Flux-managed Kubernetes cluster. HelmReleases under `clusters/main/kubernetes/**/helm-release.yaml` follow a strict canonical format so copying one to scaffold a new app is trivial.

## HelmRelease canonical format

All charts are sourced from the `truecharts` HelmRepository in `flux-system`. Five apps use the generic `app-template` chart (fetcharr, actual-auto-sync, couchdb, mousehole, newt); the rest use app-specific charts.

### Spec boilerplate (exact order)

```yaml
---
apiVersion: helm.toolkit.fluxcd.io/v2
kind: HelmRelease
metadata:
  name: <name>
  namespace: <namespace>
spec:
  interval: 15m
  chart:
    spec:
      chart: <chart>
      version: <version>
      sourceRef:
        kind: HelmRepository
        name: truecharts
        namespace: flux-system
      interval: 15m
  timeout: 20m          # custom values like 1h (nextcloud) preserved
  maxHistory: 3
  # driftDetection: { mode: warn }  — only on kubernetes-dashboard, pgadmin, renovate
  install:
    createNamespace: true
    remediation:
      retries: 3
  upgrade:
    cleanupOnFail: true
    remediation:
      retries: 3
  uninstall:
    keepHistory: false
  values:
    # ordered as below
```

Do **not** include `crds: CreateReplace` in install/upgrade — TrueCharts' newer charts don't need it, and replacing CRDs on upgrade is destructive.

### `values:` key order

Shared blocks first, in this order, then chart-specific blocks last:

1. `global`
2. `image`
3. `resources`
4. `podOptions`
5. `securityContext`
6. `credentials`
7. `secret`
8. `workload`
9. `service`
10. `ingress`
11. `persistence`
12. `cnpg`
13. `addons`
14. `affinity`
15. `portal`
16. Chart-specific blocks — named after the app (e.g. `vaultwarden:`, `nextcloud:`, `immich:`, `paperless:`), alphabetical, at the end
