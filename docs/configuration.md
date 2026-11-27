# Configuration

FleetDM is configured using the [official FleetDM Helm chart](https://github.com/fleetdm/fleet/tree/main/charts/fleet) alongside the `uds-fleet-config` UDS config chart. Root [Zarf values](../values.yaml) provide defaults for both charts (mapped with `sourcePath: "."` / `targetPath: "."`). The test bundle supplies additional values through [`values_files`](../bundle/bundle.uds.hcl).

This package targets Zarf v1 / `zarf.dev/v1beta1`. Deploy-time inputs are package values (`--values` / `--set-values`), not v1alpha1 variables.

## Table of Contents

- [Bundle Values](#bundle-values)
- [UDS Config Chart Values](#uds-config-chart-values)
- [Package Custom Resources (CR)](#package-custom-resources-cr)
- [Trust bundle](#trust-bundle)

## Bundle Values

The test bundle reads deploy-time variables in its [package values file](../bundle/values/fleetdm.yaml). Its [embedded defaults](../bundle/defaults.uds.hcl) set the domain, SSO (on), and monitoring flags.

```yaml
# bundle/values/fleetdm.yaml
domain: "{{ .vars.domain }}"
hostName: "fleet.{{ .vars.domain }}"
sso:
  enabled: {{ .vars.sso_enabled }}
monitoring:
  enabled: {{ .vars.monitoring_enabled }}
```

Set any of these variables in [`bundle/config.uds.hcl`](../bundle/config.uds.hcl) to override the embedded defaults for a deployment. For example:

```hcl
variables = {
  domain = "example.com"
}
```

Keep boolean templates unquoted so their rendered YAML values remain booleans.

MySQL passwords and `fleet.serverPrivateKey` are not set in the test bundle values file. Supply them at deploy time via a private values file or `--set-values`. Do not commit real secrets.

## UDS Config Chart Values

`uds-fleet-config` (`chart/`) renders the UDS `Package` CR and, when provided, the `fleet-server-private-key` Secret. Important keys in [values.yaml](../values.yaml):

| Key | Purpose |
| --- | --- |
| `domain` | Base domain. FleetDM is exposed at `https://fleet.<domain>`. |
| `hostName` | Hostname the FleetDM server itself uses. Keep in sync with `domain`. |
| `sso.enabled` | Keycloak SAML client via the Package CR (`protocol: saml`, SAML settings in `attributes`, credentials in `secretConfig`). FleetDM SSO is SAML 2.0, not OIDC. Enabled by default (UDS package requirement: protect end-user access via UDS Core SSO). This provisions client `uds-fleetdm` (display name `FleetDM Login`) and a Secret (default `fleet-sso`) templated with `samlIdpCertificate`, the ACS URL, Keycloak's SAML IdP URL (`https://sso.<domain>/realms/uds/protocol/saml`), and the realm entity ID (`https://sso.<domain>/realms/uds`). Enabling the Package CR only provisions the Keycloak client and Secret; still point FleetDM's own SAML settings at Keycloak: SP entity ID `uds-fleetdm`, ACS `https://fleet.<domain>/api/v1/fleet/sso/callback`. |
| `sso.secretName` | Name of the operator-generated SSO Secret (`secretConfig.name`). Default `fleet-sso`. |
| `monitoring.enabled` / `path` | ServiceMonitor scrape. Path is `/metrics` on port 8080. FleetDM only mounts `/metrics` when Prometheus basic auth is set or `FLEET_PROMETHEUS_BASIC_AUTH_DISABLE=true` (set in this package's small-dev defaults). Uptime checks stay on `/healthz`. |
| `fleet.listenPort` / `serviceName` / `selector` | Must match the official chart's Service (`fleet` / `app: fleet` / port 8080). |
| `fleet.serverPrivateKey` | `FLEET_SERVER_PRIVATE_KEY`. Required for macOS MDM. |
| `mysql` / `database` / `redis` / `valkey` / `cache` | Bundled MySQL + Valkey for small-dev. Disable and point at managed services for production. |
| `ingress.enabled` | Left `false`. The Package CR owns ingress. |
| `additionalNetworkAllow` | Extra Package CR network allow rules at deploy time. |

## Package Custom Resources (CR)

The [UDS `Package` Custom Resource](../chart/templates/uds-package.yaml) stays on `apiVersion: uds.dev/v1alpha1` (the UDS Operator API, not the Zarf package schema). It publishes the `fleet` Service on the tenant gateway with host `fleet`, so the URL is `https://fleet.<domain>`.

See [Networking patterns](./networking-patterns.md) for the allow rules.

## Trust bundle

The Package CR still wires the `uds-trust-bundle` ConfigMap and pod-reload annotations for `app=fleet`. The official FleetDM chart does not automatically mount that bundle the way the reference-package Go app did via `extraVolumes`. Treat additional CA trust as a TODO if you need custom or DoD PKI.

See [Manage trust bundles](https://docs.defenseunicorns.com/core/how-to-guides/networking/manage-trust-bundles/) for UDS Core guidance.
