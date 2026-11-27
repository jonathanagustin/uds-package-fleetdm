# UDS FleetDM Package

This repository packages [FleetDM](https://fleetdm.com) (the osquery-based device management tool at fleetdm.com) as a well-structured UDS Package for Kubernetes.

This repository is a fork of the official [uds-packages/reference-package](https://github.com/uds-packages/reference-package) template, adapted for FleetDM. It can be referenced alongside the [UDS Documentation](https://docs.defenseunicorns.com/).

This is not [UDS Fleet](https://defenseunicorns.com/platform/uds-fleet/), Defense Unicorns' edge-deployment product. The two share a name and nothing else. This repository packages FleetDM.

> [!NOTE]
> **This repository is a work-in-progress candidate for donation to the [uds-packages](https://github.com/uds-packages) org.** It has been scaffolded only: no `uds create`, `zarf`, or deploy has been run. The package targets Zarf v1 / schema `zarf.dev/v1beta1` (minimum Zarf 1.0.0).

The Zarf package, GitHub repo, and bundle are named `fleetdm` so they are not confused with UDS Fleet. Kubernetes resource names stay `fleet` (namespace, Helm release, and Services such as `fleet-mysql` and `fleet-valkey`) because that is what FleetDM's official chart expects.

## What This Demonstrates

This repository should aim to provide functional examples of the following:

* **Official Helm Chart:** Deploys the [FleetDM Helm chart](https://github.com/fleetdm/fleet/tree/main/charts/fleet) into the `fleet` namespace, with the chart's bundled MySQL 8 and Valkey subcharts enabled for a small single-node / dev install. See [Deploy Fleet on Kubernetes](https://fleetdm.com/guides/deploy-fleet-on-kubernetes).
* **Bundle Integration:** Packaging the application into a [UDS Bundle](bundle/bundle.uds.hcl).
* **Configuration:** [Package values](docs/configuration.md#bundle-values) and [UDS Config chart templates](chart/templates/).
* **Networking & Security:** [Istio Virtual Service and Network Policy](docs/networking-patterns.md) creation, publishing the app on the tenant gateway at `https://fleet.<domain>`.
* **Observability:** [Prometheus](docs/configuration.md#uds-config-chart-values) ServiceMonitor integration.
* **Authentication:** [Keycloak SAML SSO](docs/configuration.md#uds-config-chart-values) configuration (enabled by default per the UDS Core SSO requirement; FleetDM's native SSO is SAML 2.0).
* **Certificate Trust:** [UDS Core trust bundle](docs/configuration.md#trust-bundle) wiring for custom CAs, including private or DoD PKI.

The bundled database and cache are for dev and test only. For production, disable the subcharts and point FleetDM at managed MySQL and Redis/Valkey.

## Prerequisites

This package is designed to be deployed on top of [UDS Core](https://github.com/defenseunicorns/uds-core). Please ensure the following dependencies are configured prior to deployment:

* **uds-cli and Zarf:** Local development requires [uds-cli](https://github.com/defenseunicorns/uds-cli?tab=readme-ov-file#install) with Zarf >= 1.0.0, which understands `zarf.dev/v1beta1`.
* **MySQL and Valkey:** The small-dev defaults use the official chart's bundled subcharts. You do not need the `postgres-operator` or `minio-operator` packages included in the upstream reference-package test bundle.
* **Monitoring:** To successfully demonstrate the monitoring features, you will need to install the `k3d-core-demo` bundle rather than the `k3d-core-slim-dev` bundle.

> [!TIP]
> `k3d-core-demo` is set as the default k3d bundle if you run `uds run default` in the root directory.

Do not run the Quick Start commands until the [Work In Progress](#work-in-progress) items below are resolved.

## Quick Start
### UDS Tasks (for local dev and CI)

*For local dev, this requires you install [uds-cli](https://github.com/defenseunicorns/uds-cli?tab=readme-ov-file#install)

The UDS Tasks can be found in the `tasks.yaml`
> [!TIP]
> To get a list of tasks to run you can use `uds run --list`!
### Deployment
#### If you already have UDS Core installed

This will create the package, create the test-bundle, then deploy in the k3d cluster.
```bash
uds run dev
```

#### If you do not have UDS Core installed

This will stand up the k3d cluster, create the package, create the test-bundle, then deploy in the k3d cluster.
```bash
uds run default
```
#### Access the WebUI
Once the app is deployed, it can be accessed in the web browser at https://fleet.uds.dev

The commands above are documented for later use and were not executed as part of this scaffold. Deploy-time secrets (`mysql.auth.password`, `mysql.auth.rootPassword`, and, for MDM, `fleet.serverPrivateKey`) must be supplied via a private values file or `--set-values`. Do not commit real secrets.

## Work In Progress

Please resolve the following before the first `uds create`:

* **Image Tags:** Resolved from official Fleet Helm chart `v7.0.34` (and its mysql 1.0.0 / valkey 0.9.3 subcharts): `fleetdm/fleet:v4.96.0`, `mysql:8.4`, and `docker.io/valkey/valkey:9.0.1`. Re-confirm with `uds zarf dev find-images` (needs Zarf >= 1.0.0) if you bump the chart.
* **Helm Chart Ref:** Confirm that Zarf can pull the official chart from `https://fleetdm.github.io/fleet/charts`. No official OCI chart ref was found; the documented install is this Helm repo. Chart `v7.0.34` was the latest in that index as of this change.
* **Secrets:** Supply `mysql.auth.password`, `mysql.auth.rootPassword`, and `fleet.serverPrivateKey` (needed for macOS MDM) at deploy time. Do not commit real secrets.
* **Networking and SSO:** The ServiceMonitor scrapes `/metrics` on port 8080; `/metrics` is enabled for this small-dev default via `FLEET_PROMETHEUS_BASIC_AUTH_DISABLE=true` (FleetDM leaves the endpoint unmounted otherwise). SSO is enabled by default and provisions a Keycloak SAML client (`uds-fleetdm`, not OIDC) with SAML settings in the Package CR `attributes` map and credentials in `secretConfig` (Secret `fleet-sso`). Enabling the Package CR only provisions the Keycloak client and Secret; still configure FleetDM's own SAML settings against Keycloak (`https://sso.<domain>/realms/uds/protocol/saml`, realm entity `https://sso.<domain>/realms/uds`, SP entity ID `uds-fleetdm`, and the generated `samlIdpCertificate`). Tighten the Package CR's `Anywhere:443` egress for production.
* **Unicorn Flavor:** The `unicorn` flavor currently uses the same official images as `upstream`. Replace those if a hardened rebuild is added.
* **License:** Confirm license and ownership before donating to `uds-packages`. This fork still carries the upstream reference-package license.

## Releases

No FleetDM package artifacts have been published from this fork yet. The upstream template's released packages can be found in [ghcr](https://github.com/uds-packages/reference-package/pkgs/container/reference-package).

### Verify a Package
When this package publishes signed artifacts, verify them using [Zarf's Keyless Signing](https://docs.zarf.dev/ref/package-signing/#using-keyless-signing), following the upstream template:

```bash
uds zarf package verify "oci://ghcr.io/uds-packages/reference-package:0.3.0-uds.2-upstream" \
  --certificate-identity "https://github.com/uds-packages/reference-package/.github/workflows/release.yaml@refs/heads/main" \
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com"
```

For a `unicorn` package, use `oci://ghcr.io/uds-packages/private/reference-package:<VERSION>-unicorn`
as the package source. Update the OCI path and identity for this fork's releases once they exist.

## Contributing

Please see the [CONTRIBUTING.md](./CONTRIBUTING.md)
