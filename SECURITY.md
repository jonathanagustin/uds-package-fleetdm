# Security Policy

This repository is a UDS (Unified Delivery Stack) package that wraps [FleetDM](https://fleetdm.com) for deployment on UDS Core. It is not Defense Unicorns' "UDS Fleet" edge product, and it is not the upstream FleetDM application itself.

## Supported Versions

As this package has not yet reached v1.0.0, only the current latest minor release of this package is supported.

## Reporting a vulnerability in this UDS package

Please report vulnerabilities in the packaging, Helm or Zarf configuration, network policy, or the Keycloak SAML SSO integration (`uds-fleetdm` client, `secretConfig`, and related Package CR settings) through this repository's [GitHub Security Advisories](https://github.com/jonathanagustin/uds-package-fleetdm/security/advisories/new).

If you are unable to use GitHub Security Advisories, open a private report with the repository maintainers. TODO: add a dedicated security contact email before donation to `uds-packages`.

Do not file a public issue for unpatched vulnerabilities.

## Reporting a vulnerability in FleetDM itself

Vulnerabilities in the upstream FleetDM application, images, or API should be reported to FleetDM, not this packaging repository. See FleetDM's [security policy](https://github.com/fleetdm/fleet/security/policy):

- Vulnerability Disclosure Program: <https://bugbop.com/programs/b5f2f20e-fe4d-466b-a474-6db65b4d2bb3>
- Coordinated disclosure: security at fleetdm.com (PGP key is on the policy page)

## SAML and Keycloak SSO

This package provisions a Keycloak SAML 2.0 client (`uds-fleetdm`) via the UDS Package CR. Enabling the Package CR only creates the Keycloak client and the `fleet-sso` Secret. FleetDM's own SAML settings must still be pointed at Keycloak at deploy time (SP entity ID `uds-fleetdm`, ACS `https://fleet.<domain>/api/v1/fleet/sso/callback`, IdP SSO and metadata URLs, and the `samlIdpCertificate` from the generated secret). Misconfiguration of that deploy-time wiring can affect authentication. Report packaging or integration issues here, and report flaws in FleetDM's SAML implementation upstream.
