# uds-package-fleetdm

WIP UDS package that wraps [fleetdm](https://fleetdm.com) (the osquery-based device management tool at fleetdm.com) so it can be delivered to a Kubernetes cluster with [UDS](https://docs.defenseunicorns.com/) and [Zarf](https://docs.zarf.dev/).

This repository is a **fork** of the official [uds-packages/reference-package](https://github.com/uds-packages/reference-package) template, adapted for fleetdm.

This is **not** [UDS Fleet](https://defenseunicorns.com/platform/uds-fleet/), Defense Unicorns' edge-deployment product. The two share a name and nothing else. This repository packages fleetdm.com's Fleet.

**This repository is a work-in-progress candidate for donation to the [uds-packages](https://github.com/uds-packages) org.** It has been scaffolded only: no `uds create`, `zarf`, or deploy has been run.

This package is authored for **Zarf v1 / schema `zarf.dev/v1beta1`**, with a minimum Zarf version of **1.0.0** (`build.versionRequirements`). See [Migrating from v1alpha1 to v1beta1](https://docs.zarf.dev/best-practices/v1alpha1-to-v1beta1/) and [Variables to Values](https://docs.zarf.dev/best-practices/variables-to-values/). Create and deploy require a Zarf or uds-cli that understands v1beta1.

Kubernetes resource names stay `fleet` (namespace, Helm release, Services such as `fleet-mysql` and `fleet-valkey`) because that is what fleetdm's official chart expects. The Zarf package, GitHub repo, and bundle are named `fleetdm` so they are not confused with UDS Fleet.

## What this package deploys

On a UDS-capable Kubernetes cluster (for example a local [uds-k3d](https://github.com/defenseunicorns/uds-k3d) cluster already running UDS Core), this package:

1. Deploys a local **UDS Package** config chart (`chart/`) that publishes fleetdm on the tenant gateway at `https://fleet.<domain>` and sets baseline network policy plus a monitor placeholder.
2. Deploys the official **fleetdm Helm chart** into the `fleet` namespace, with the chart's bundled **MySQL 8** and **Valkey** (Redis-compatible) subcharts enabled for a small single-node / dev install.

The bundled database and cache are for dev and test only. For production, disable the subcharts and point fleetdm at managed MySQL and Redis/Valkey. See [Deploy Fleet on Kubernetes](https://fleetdm.com/guides/deploy-fleet-on-kubernetes).

## Prerequisites

This package is designed to be deployed on top of [UDS Core](https://github.com/defenseunicorns/uds-core). You need [uds-cli](https://github.com/defenseunicorns/uds-cli?tab=readme-ov-file#install) with Zarf >= 1.0.0.

* **MySQL and Valkey:** the small-dev defaults use the official chart's bundled subcharts. You do not need the `postgres-operator` or `minio-operator` packages the upstream reference-package test bundle includes.
* **Monitoring:** to exercise the ServiceMonitor, install a UDS Core bundle that includes monitoring (for example `k3d-core-demo`) rather than `k3d-core-slim-dev`.

> [!TIP]
> `uds run default` stands up the k3d test cluster via the shared [uds-common](https://github.com/defenseunicorns/uds-common) setup tasks, then creates and deploys this package. Do not run that until the TODOs below are resolved.

## Quick Start

### UDS Tasks (for local dev and CI)

The UDS / Maru tasks are in `tasks.yaml`. List them with `uds run --list`.

### Deployment

These commands are documented here and in `tasks.yaml` but were **not executed** in this scaffold. Before the first create, finish the [human TODOs](#todos-a-human-must-finalize).

#### If you already have UDS Core installed

```bash
uds run dev
```

This creates the package, creates the test bundle, and deploys it to the current cluster.

#### If you do not have UDS Core installed

```bash
uds run default
```

This stands up the k3d cluster, creates the package, creates the test bundle, and deploys it.

You can also deploy the package tarball directly with package values:

```bash
uds zarf package deploy zarf-package-fleetdm-*.tar.zst --values /path/to/private-values.yaml --confirm
```

Do not commit real secrets. Supply `mysql.auth.password`, `mysql.auth.rootPassword`, and (for MDM) `fleet.serverPrivateKey` at deploy time.

#### Access the WebUI

Once deployed, fleetdm should be reachable at `https://fleet.uds.dev` (or `https://fleet.<domain>`).

## TODOs a human must finalize

- Exact fleetdm container image tag (scaffold uses `fleetdm/fleet:v4.96.0`, the `appVersion` from Helm chart `v7.0.34` at the time of writing). Confirm with `uds zarf dev find-images`.
- Exact fleetdm Helm chart version and that Zarf can pull it from `https://fleetdm.github.io/fleet/charts` (no official OCI chart ref was found; the documented install is this Helm repo). Chart `v7.0.34` is the latest in that index as of this change.
- Exact Valkey image tag pulled by the chart's Valkey subchart (fleetdm currently pins Valkey chart `0.9.3`). `valkey/valkey:8` is a placeholder. Run `uds zarf dev find-images`.
- MySQL image tag (`mysql:8.4` matches the in-tree subchart default; still confirm with find-images).
- Deploy-time secrets: `mysql.auth.password`, `mysql.auth.rootPassword`, and `fleet.serverPrivateKey` (needed for macOS MDM).
- Monitor path (`/healthz` vs `/metrics`), optional Keycloak SSO, and tightening the Package CR's `Anywhere:443` egress.
- The `unicorn` flavor currently uses the same official images as `upstream`. Replace those if a hardened rebuild is added.
- License and ownership for a future donation to `uds-packages` (this fork still carries the upstream reference-package license). Confirm before donating.

## Releases

No fleetdm package artifacts have been published from this fork yet. The upstream template's releases live in [ghcr.io/uds-packages/reference-package](https://github.com/uds-packages/reference-package/pkgs/container/reference-package).

## Contributing

Please see the [CONTRIBUTING.md](./CONTRIBUTING.md).

## References

- [Deploy Fleet on Kubernetes](https://fleetdm.com/guides/deploy-fleet-on-kubernetes)
- [fleetdm Helm chart](https://github.com/fleetdm/fleet/tree/main/charts/fleet)
- [Create a UDS Package](https://docs.defenseunicorns.com/core/main/how-to-guides/packaging-applications/create-uds-package/)
- [UDS bundles](https://docs.defenseunicorns.com/core/main/concepts/configuration--packaging/bundles/)
- [Zarf v1alpha1 to v1beta1](https://docs.zarf.dev/best-practices/v1alpha1-to-v1beta1/)
- [Zarf Variables to Values](https://docs.zarf.dev/best-practices/variables-to-values/)
- [Zarf v1beta1 package schema](https://docs.zarf.dev/schema/v1beta1-package/)
- [uds-packages/reference-package](https://github.com/uds-packages/reference-package)
- [uds-cli](https://github.com/defenseunicorns/uds-cli)
