# Configuration

fleetdm is configured using the [official fleetdm Helm chart](https://github.com/fleetdm/fleet/tree/main/charts/fleet) alongside the `uds-fleet-config` UDS config chart. Root [Zarf values](../values.yaml) provide defaults for both charts (mapped with `sourcePath: "."` / `targetPath: "."`). The test bundle supplies additional values through [`values_files`](../bundle/bundle.uds.hcl).

This package targets Zarf v1 / `zarf.dev/v1beta1`. Deploy-time inputs are package values (`--values` / `--set-values`), not v1alpha1 variables.

## Table of Contents

- [Bundle Values](#bundle-values)
- [UDS Config Chart Values](#uds-config-chart-values)
- [Package Custom Resources (CR)](#package-custom-resources-cr)
- [Trust bundle](#trust-bundle)

## Bundle Values

The test bundle reads deploy-time variables in its [package values file](../bundle/values/fleetdm.yaml). Its [embedded defaults](../bundle/defaults.uds.hcl) set the domain, SSO (off), and monitoring flags.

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
| `domain` | Base domain. fleetdm is exposed at `https://fleet.<domain>`. |
| `hostName` | Hostname the fleetdm server itself uses. Keep in sync with `domain`. |
| `sso.enabled` | Optional Keycloak SSO via the Package CR. Off by default; validate before enabling. |
| `monitoring.enabled` / `path` | ServiceMonitor scrape. Path defaults to `/healthz` (TODO: confirm vs `/metrics`). |
| `fleet.listenPort` / `serviceName` / `selector` | Must match the official chart's Service (`fleet` / `app: fleet` / port 8080). |
| `fleet.serverPrivateKey` | `FLEET_SERVER_PRIVATE_KEY`. Required for macOS MDM. |
| `mysql` / `database` / `redis` / `valkey` / `cache` | Bundled MySQL + Valkey for small-dev. Disable and point at managed services for production. |
| `ingress.enabled` | Left `false`. The Package CR owns ingress. |
| `additionalNetworkAllow` | Extra Package CR network allow rules at deploy time. |

## Package Custom Resources (CR)

The [UDS `Package` Custom Resource](../chart/templates/uds-package.yaml) stays on `apiVersion: uds.dev/v1alpha1` (the UDS Operator API, not the Zarf package schema). It publishes the `fleet` Service on the tenant gateway with host `fleet`, so the URL is `https://fleet.<domain>`.

See [Networking patterns](./networking-patterns.md) for the allow rules.

## Trust bundle

The Package CR still wires the `uds-trust-bundle` ConfigMap and pod-reload annotations for `app=fleet`. The official fleetdm chart does not automatically mount that bundle the way the reference-package Go app did via `extraVolumes`. Treat additional CA trust as a TODO if you need custom or DoD PKI.

See [Manage trust bundles](https://docs.defenseunicorns.com/core/how-to-guides/networking/manage-trust-bundles/) for UDS Core guidance.
