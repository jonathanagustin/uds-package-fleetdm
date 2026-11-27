# Copyright 2026 Defense Unicorns
# SPDX-License-Identifier: AGPL-3.0-or-later OR LicenseRef-Defense-Unicorns-Commercial

# Test bundle for the FleetDM UDS package.
# kind / bundle_api_version remain the UDS bundle schema (not Zarf v1beta1).
# The official reference-package bundle also pulls postgres-operator and
# minio-operator; this small-dev FleetDM package uses the chart's bundled
# MySQL + Valkey subcharts instead, so those operators are not included.

uds {
  bundle_api_version = "uds.dev/v1alpha1"
}

metadata {
  name        = "fleetdm-test"
  description = "A UDS bundle for deploying FleetDM (fleetdm.com) on a development cluster"
  version     = "4.96.0-uds.0"
}

package "fleetdm" {
  # Tarball name follows metadata.name + version in the root zarf.yaml.
  # Created by `uds run create-dev-package` (not run as part of this scaffold).
  source       = "../zarf-package-fleetdm-${sys.arch}-4.96.0-uds.0.tar.zst"
  values_files = ["values/fleetdm.yaml"]

  signature_verification {
    verify = false
  }
}
