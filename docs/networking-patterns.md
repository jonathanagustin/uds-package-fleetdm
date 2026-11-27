# Networking patterns

UDS packages declare their networking in a `Package` CR. The UDS Operator translates those declarations into Kubernetes `NetworkPolicy` and Istio resources, so package authors never write those directly.

> [!NOTE]
> For a full explanation of the networking model, see [Networking & Service Mesh](https://docs.defenseunicorns.com/core/concepts/core-features/networking/) and the [Packages CR reference](https://docs.defenseunicorns.com/core/reference/operator--crds/packages-v1alpha1-cr/).

## Standard package network block

A typical UDS package network block covers three concerns: exposing the application through a gateway, scoped intra-namespace communication, and egress to its dependencies.

This package exposes FleetDM on the tenant gateway at `https://fleet.<domain>` and uses IntraNamespace allow rules for the bundled MySQL and Valkey subcharts (they run in the `fleet` namespace).

```yaml
# chart/templates/uds-package.yaml
spec:
  network:
    serviceMesh:
      mode: ambient
    expose:
      - service: fleet
        selector:
          app: fleet
        gateway: tenant
        host: fleet                    # resolves to fleet.<domain>
        port: 8080

    allow:
      - direction: Ingress
        remoteGenerated: IntraNamespace

      - direction: Egress
        remoteGenerated: IntraNamespace
        description: FleetDM to bundled MySQL and Valkey in the fleet namespace
```

## Non-authservice SSO

Applications that handle SAML or OIDC natively (not through authservice) need to add the Keycloak network rules manually. The operator only generates these automatically for authservice clients. This package includes those rules only when `sso.enabled` is true (it is false by default). FleetDM uses SAML against Keycloak, not OIDC.

```yaml
# chart/templates/uds-package.yaml
allow:
  # Direct backend connection to Keycloak
  - direction: Egress
    remoteNamespace: keycloak
    remoteSelector:
      app.kubernetes.io/name: keycloak
    selector:
      app: fleet
    port: 8080
    description: "Keycloak SAML IdP backend"

  # Keycloak SAML IdP metadata URL resolves through the tenant gateway, not directly
  - direction: Egress
    remoteNamespace: istio-tenant-gateway
    remoteSelector:
      app: tenant-ingressgateway
    selector:
      app: fleet
    port: 443
    description: "Keycloak via tenant gateway for SAML IdP metadata"
```

## External egress

To reach a known external host, use `remoteHost`. Each host requires its own entry.

```yaml
# chart/templates/uds-package.yaml
allow:
  - direction: Egress
    selector:
      app: fleet
    remoteHost: api.example.com        # exact hostname - wildcards are not supported
    port: 443
    description: "External API"
```

This scaffold currently includes a temporary `remoteGenerated: Anywhere` rule on port 443 for optional FleetDM vulnerability feeds and integrations. That is broader than `remoteHost`. TODO: tighten it for production.

> [!IMPORTANT]
> `remoteGenerated: Anywhere` opens unrestricted egress. Prefer a specific `remoteHost` or scoped `remoteNamespace` rule wherever the target is known.

## Extending network rules at deploy time

Packages expose an `additionalNetworkAllow` key so deployers can inject rules for integrations not known at package-authoring time:

```yaml
# bundle/values/fleetdm.yaml
additionalNetworkAllow:
  - direction: Egress
    selector:
      app: fleet
    remoteNamespace: my-service
    remoteSelector:
      app: my-service
    port: 8080
    description: "Custom integration"
```
