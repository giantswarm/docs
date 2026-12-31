---
title: Install the standalone Observability Platform
linkTitle: Install the platform
diataxis_content_type: how-to-guide
description: Configure and run the installer that deploys the standalone Giant Swarm Observability Platform into your own Kubernetes cluster, then check and uninstall it.
weight: 30
menu:
  principal:
    identifier: overview-observability-standalone-install
    parent: overview-observability-standalone
last_review_date: 2026-12-31
owner:
  - https://github.com/orgs/giantswarm/teams/team-atlas
user_questions:
  - How do I install the standalone Observability Platform?
  - How do I configure the standalone Observability Platform installer?
  - How do I check that the standalone Observability Platform runs?
  - How do I send data to the standalone Observability Platform?
  - How do I uninstall the standalone Observability Platform?
  - Which release of the standalone Observability Platform does this guide install?
---

The installer deploys the standalone Observability Platform into your cluster with one script. This guide shows you how to configure it, run it, check the result, and uninstall the platform.

Before you start, complete these guides:

1. [Prepare your environment]({{< relref "/overview/observability/standalone/prepare-your-environment" >}}).
2. [Install the prerequisites]({{< relref "/overview/observability/standalone/install-prerequisites" >}}).

You also need the installer archive and the credentials for Giant Swarm's private registry, `gsociprivate.azurecr.io`. Your account engineer gives you both.

## Get the installer

The installer is the archive `observability-platform-installer-<version>.tar.gz`. Its version is the release of the platform chart it installs. It holds the install script, its configuration, and the values of every release.

This guide describes release 0.3.0. Its archive is `observability-platform-installer-0.3.0.tar.gz`.

Extract it and change into its folder. Run every command of this guide from there:

```sh
tar -xzf observability-platform-installer-<version>.tar.gz
cd observability-platform-installer-<version>
```

## Copy the configuration

The installer reads two files:

- `values/observability-platform.yaml`, the Helm values of the platform.
- `setup/config/config.env`, the configuration of the install script.

Copy both outside the installer folder. Your changes then survive the next installer version:

{{< tabs >}}
{{< tab title="Linux and macOS" active="true" >}}

```sh
mkdir -p "$HOME/observability-platform"
cp values/observability-platform.yaml setup/config/config.env "$HOME/observability-platform/"
```

{{< /tab >}}
{{< tab title="Windows" >}}

```powershell
New-Item -ItemType Directory -Force "$HOME\observability-platform"
Copy-Item values\observability-platform.yaml, setup\config\config.env "$HOME\observability-platform\"
```

{{< /tab >}}
{{< /tabs >}}

## Write the platform values

Edit your copy of `observability-platform.yaml`. Its defaults use example hostnames under `localhost` and an example token issuer: replace them with yours.

### Object storage

Set the object storage backend and the bucket names you created:

{{< tabs >}}
{{< tab title="Amazon S3" active="true" >}}

```yaml
global:
  objectStorage:
    backend: s3
    s3:
      endpoint: s3.eu-west-1.amazonaws.com
      region: eu-west-1
    buckets:
      mimirBlocks: <prefix>-mimir-blocks
      mimirAlertmanager: <prefix>-mimir-alertmanager
      mimirRuler: <prefix>-mimir-ruler
      loki: <prefix>-loki
      tempo: <prefix>-tempo
```

{{< /tab >}}
{{< tab title="S3-compatible store" >}}

```yaml
global:
  objectStorage:
    backend: s3
    s3:
      endpoint: <store-host>:<port>
```

The endpoint has no scheme. With the default bucket names, you don't need to set `buckets`.

{{< /tab >}}
{{< tab title="Azure Blob Storage" >}}

```yaml
global:
  objectStorage:
    backend: azure
    azure:
      accountName: <storage-account>
```

With the default container names, you don't need to set `buckets`.

{{< /tab >}}
{{< /tabs >}}

### Features

The values file turns on the Grafana route, the agent write routes, the Observability Platform API, and Grafana backups. Configure the features you picked, and set `enabled: false` on the others.

The routes attach to the Gateway `giantswarm-default` in `envoy-gateway-system`, on its listener `https`. For another Gateway, set the `parentRefs` of each route, as the [Gateway guide](https://github.com/giantswarm/observability-platform/blob/main/docs/GATEWAY.md) shows.

**Base domain**. Every route serves a hostname under this domain:

```yaml
global:
  domain: <domain>
```

**Grafana route**. Serves Grafana at `grafana.<domain>`:

```yaml
grafana:
  grafana:
    route:
      main:
        enabled: true
        hostnames:
          - grafana.<domain>
        parentRefs:
          - name: giantswarm-default
            namespace: envoy-gateway-system
            sectionName: https
    grafana.ini:
      server:
        root_url: https://grafana.<domain>
```

**Agent write routes**. Accept metrics, logs, and traces from agents at `mimir.<domain>`, `write.loki.<domain>`, and `tempo.<domain>`:

```yaml
mimir:
  routes:
    gateway:
      enabled: true
loki:
  gatewayRoute:
    enabled: true
tempo:
  routes:
    https:
      enabled: true
    grpc:
      enabled: true
```

**Observability Platform API**. Accepts reads and writes at `observability.<domain>`, with a token from your OIDC issuer:

```yaml
observabilityPlatformApi:
  enabled: true
observability-platform-api:
  auth:
    jwt:
      providers:
        - name: <issuer-name>
          issuer: https://issuer.example.com
          remoteJWKS:
            uri: https://issuer.example.com/keys
          extractFrom:
            headers:
              - name: Authorization
                valuePrefix: "Bearer "
```

**Grafana backups**. Back up Grafana's database every hour to the `grafana-postgresql` bucket. Amazon S3 and S3-compatible stores only:

```yaml
global:
  objectStorage:
    buckets:
      grafanaPostgresql: <prefix>-grafana-postgresql
grafana:
  postgresqlCluster:
    backup:
      enabled: true
```

**Alert routing**. Use the Alertmanager config you created as a prerequisite:

```yaml
defaultAlertmanagerConfig:
  enabled: false
```

To keep some settings apart, for example per environment, write them in more values files. The next step passes them to the script.

## Configure the install script

Edit your copy of `config.env`. Set:

- `PLATFORM_CHART_VERSION` to the release of the platform chart to install. The installer's `config.env` already holds the installer's own version. An empty value installs the latest release.
- `PLATFORM_VALUES` to your values file, then any other values files, separated by spaces. Later files win.
- `KUBE_CONTEXT` to your cluster's kubeconfig context. Leave it empty for the current context.

```sh
PLATFORM_VALUES="$HOME/observability-platform/observability-platform.yaml"
KUBE_CONTEXT=<context>
```

The other settings are toggles, set to `true` or `false`. Turn on the prerequisites you want the script to install:

| Toggle | Default | Installs |
| --- | --- | --- |
| `INSTALL_ENVOY_GATEWAY` | `false` | Envoy Gateway and the Gateway API custom resource definitions |
| `CREATE_GATEWAY` | `false` | The Gateway `giantswarm-default`. Set `GATEWAY_OVERLAY=base` to expose it through a Service of type `LoadBalancer`: the default, `kind`, is for local kind clusters. Its `https` listener reads its certificate from the Secret `local-https-tls`. |
| `CREATE_TLS_SECRET` | `false` | A self-signed certificate for the Gateway, for tests only. Needs `DEPLOY_JWT_ISSUER`. |
| `DEPLOY_JWT_ISSUER` | `false` | A local token issuer, for tests only |
| `INSTALL_CERT_MANAGER` | `false` | cert-manager |
| `INSTALL_PLUGIN_BARMAN_CLOUD` | `false` | The barman-cloud plugin, for Grafana backups |
| `INSTALL_CNPG` | `true` | The CloudNativePG (CNPG) operator, for Grafana on PostgreSQL |
| `CREATE_GRAFANA_SECRET_KEY` | `true` | The Secret `grafana-secret-key`, when it's missing |

The comments in `config.env` describe each setting and the release versions.

## Run the installer

The install script pulls charts from two OCI registries:

- The platform chart comes from Giant Swarm's private registry, `oci://gsociprivate.azurecr.io/charts/giantswarm/observability-platform`.
- The other Giant Swarm charts come from Giant Swarm's public registry, `oci://gsoci.azurecr.io/charts/giantswarm`.

Log in to the private registry with the credentials from your account engineer:

```sh
helm registry login gsociprivate.azurecr.io
```

Run the install script with your copy of `config.env`:

{{< tabs >}}
{{< tab title="Linux and macOS" active="true" >}}

```sh
LOCAL_CONFIG="$HOME/observability-platform/config.env" setup/scripts/install.sh
```

{{< /tab >}}
{{< tab title="Windows" >}}

```powershell
$env:LOCAL_CONFIG = "$HOME\observability-platform\config.env"
powershell -ExecutionPolicy Bypass -File setup\scripts\install.ps1
```

On Windows, keep the values files in a path without spaces, since `PLATFORM_VALUES` splits on spaces. To give a setting an empty value, set it in your copy of `config.env`: `$env:NAME = ''` removes the variable `NAME`.

{{< /tab >}}
{{< /tabs >}}

Before it changes anything, the script checks three things:

- It can read the platform chart from the registry.
- The toggles fit together.
- Grafana's database will have the CNPG operator and the Secret `grafana-secret-key`.

It then installs, in this order:

1. Envoy Gateway, cert-manager, the Gateway, and its certificate, as toggled.
2. The observability-operator.
3. The CNPG operator and the barman-cloud plugin, as toggled.
4. The Secret `grafana-secret-key`, as toggled.
5. The Observability Platform, with your values files.

The script turns off each feature whose prerequisites the cluster lacks, and prints a note for each one:

- Without Envoy Gateway, it turns off the Grafana route, the agent write routes, and the Observability Platform API.
- Without `DEPLOY_JWT_ISSUER`, it turns off the Observability Platform API while your values trust the local token issuer.
- Without the barman-cloud plugin, it turns off Grafana backups.

The script is safe to run again.

## Check the install

Check that every pod runs:

```sh
kubectl get pods --namespace monitoring
```

Check that each HorizontalPodAutoscaler reads its metrics. No target shows `<unknown>`:

```sh
kubectl get hpa --namespace monitoring
```

The install notes print how to reach Grafana and log in.

Keep a copy of Grafana's secret key outside the cluster. A restore of Grafana's database needs the same key:

```sh
kubectl get secret grafana-secret-key --namespace monitoring -o jsonpath='{.data.secret-key}' | base64 -d; echo
```

## Send data (optional)

Agents push data through the agent write routes, with an AgentCredential. Create one for each agent and backend:

```yaml
apiVersion: observability.giantswarm.io/v1alpha1
kind: AgentCredential
metadata:
  name: alloy-metrics
  namespace: my-team
spec:
  backend: metrics    # metrics, logs, or traces
```

The platform creates a Secret with the same name and namespace. It holds the agent's `username` and `password`:

```sh
kubectl get secret alloy-metrics -n my-team -o jsonpath='{.data.password}' | base64 -d; echo
```

The [Alloy guide](https://github.com/giantswarm/observability-platform/blob/main/docs/ALLOY.md) deploys a sample Alloy agent that pushes with its own AgentCredentials.

## Uninstall

Uninstall in the opposite order: the platform first, then the operators. Uninstalling the platform deletes Grafana's database and its volumes. The data in your buckets stays.

```sh
helm uninstall observability-platform --namespace monitoring
helm uninstall cloudnative-pg --namespace monitoring
helm uninstall observability-operator --namespace monitoring
```

Then uninstall the prerequisites the script installed for you.

## Next steps

If the install fails, or a check doesn't pass, follow [Troubleshoot the standalone Observability Platform]({{< relref "/overview/observability/standalone/troubleshoot" >}}).

If you need help with the install, contact your Giant Swarm account engineer. For sharing any secret with us, read [Sharing secrets with our team]({{< relref "/overview/security/sharing-secrets" >}}) first.
