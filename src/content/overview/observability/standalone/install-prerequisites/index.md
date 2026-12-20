---
title: Install the prerequisites of the standalone Observability Platform
linkTitle: Install the prerequisites
diataxis_content_type: how-to-guide
description: Create the namespace, buckets, Secrets, Gateway, and certificate that the standalone Giant Swarm Observability Platform needs before you install it.
weight: 20
menu:
  principal:
    identifier: overview-observability-standalone-install-prerequisites
    parent: overview-observability-standalone
last_review_date: 2026-11-30
owner:
  - https://github.com/orgs/giantswarm/teams/team-atlas
user_questions:
  - What do I need to install in my cluster before the standalone Observability Platform?
  - How do I create the object storage buckets and credentials for the standalone Observability Platform?
  - How do I set up the Gateway and TLS certificate for the standalone Observability Platform?
  - How do I send alerts from the standalone Observability Platform to my paging system?
  - Which prerequisites can the installer set up for me?
---

The standalone Observability Platform needs a few resources in your cluster before the install: a namespace, object storage buckets, credentials, and, for external access, a Gateway with a certificate. This guide walks you through each of them.

Before you start, prepare your environment as described in [Prepare your environment]({{< relref "/overview/observability/standalone/prepare-your-environment" >}}).

## Prerequisites at a glance

Some prerequisites are always needed. Others depend on the features you pick. The installer can set up several of them for you, through a toggle in its `config.env` file:

| Prerequisite | Needed for | Installer toggle |
| --- | --- | --- |
| [The `monitoring` namespace](#create-the-namespace) | Always | None |
| [Object storage buckets](#create-the-buckets) | Always | None |
| [Object storage credentials](#create-the-object-storage-credentials) | Always, unless you use workload identity | None |
| [Envoy Gateway](#install-envoy-gateway) | External access | `INSTALL_ENVOY_GATEWAY` |
| [cert-manager](#install-cert-manager) | Certificates from an ACME issuer, Grafana backups | `INSTALL_CERT_MANAGER` |
| [A Gateway with a TLS certificate](#create-the-gateway) | External access | None for production use |
| [DNS records](#create-the-dns-records) | External access | None |
| [Alertmanager config](#create-the-alertmanager-config) | Alert routing | None |
| [The Grafana database](#prepare-the-grafana-database) | Grafana on PostgreSQL, the default | `INSTALL_CNPG`, `CREATE_GRAFANA_SECRET_KEY`, both on by default |
| [Grafana backup plugin](#prepare-the-grafana-database) | Grafana backups | `INSTALL_PLUGIN_BARMAN_CLOUD` |

Run every command with a kubeconfig that points at the cluster and grants `cluster-admin`.

## Create the namespace

The platform installs into the `monitoring` namespace only. Create it:

```sh
kubectl create namespace monitoring
```

## Create the buckets

The platform doesn't create its buckets. Create five private buckets, plus a sixth one, `grafana-postgresql`, if you want Grafana backups. Use your own names if the defaults are taken. You give the names to the installer later.

{{< tabs >}}
{{< tab title="Amazon S3" active="true" >}}

Amazon S3 bucket names are global, so add a prefix. Create the buckets and block public access:

```sh
REGION=eu-west-1
PREFIX=<company>

for b in mimir-blocks mimir-alertmanager mimir-ruler loki tempo; do
  aws s3api create-bucket --bucket "$PREFIX-$b" --region "$REGION" \
    --create-bucket-configuration LocationConstraint="$REGION"
  aws s3api put-public-access-block --bucket "$PREFIX-$b" --region "$REGION" \
    --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
done
```

In `us-east-1`, drop `--create-bucket-configuration`. AWS rejects it in that region only.

`BucketAlreadyExists` means another AWS account owns the name. Pick another prefix.

{{< /tab >}}
{{< tab title="S3-compatible store" >}}

Create the buckets on your store's endpoint:

```sh
ENDPOINT=<store-host>:<port>

for b in mimir-blocks mimir-alertmanager mimir-ruler loki tempo; do
  aws s3api create-bucket --bucket "$b" --endpoint-url "https://$ENDPOINT"
done
```

Add `--region <region>` when your store checks the signing region.

{{< /tab >}}
{{< tab title="Azure Blob Storage" >}}

On Azure, a bucket is a container in one storage account. Create a StorageV2 account with the Hot access tier and TLS 1.2, then the containers:

```sh
RESOURCE_GROUP=<resource-group>
LOCATION=<location>
ACCOUNT=<storage-account>

az storage account create --name "$ACCOUNT" --resource-group "$RESOURCE_GROUP" \
  --location "$LOCATION" --kind StorageV2 --access-tier Hot --sku Standard_ZRS \
  --min-tls-version TLS1_2 --https-only true --allow-blob-public-access false \
  --allow-shared-key-access true

KEY=$(az storage account keys list --account-name "$ACCOUNT" \
  --resource-group "$RESOURCE_GROUP" --query '[0].value' -o tsv)

for c in mimir-blocks mimir-alertmanager mimir-ruler loki tempo; do
  az storage container create --name "$c" --account-name "$ACCOUNT" --account-key "$KEY"
done
```

`Standard_ZRS` keeps data across zones. Pick `Standard_LRS` if you don't need that.

{{< /tab >}}
{{< /tabs >}}

## Create the object storage credentials

Mimir, Loki, and Tempo read the object storage credentials from one Secret in the `monitoring` namespace. The Secret name and its key names are fixed.

{{< tabs >}}
{{< tab title="Amazon S3 and S3-compatible" active="true" >}}

Create the Secret with an access key:

```sh
kubectl create secret generic observability-platform-object-storage \
  --namespace monitoring \
  --from-literal=AWS_ACCESS_KEY_ID=<access-key-id> \
  --from-literal=AWS_SECRET_ACCESS_KEY=<secret-access-key>
```

The key needs `s3:ListBucket` on the buckets, and `s3:GetObject`, `s3:PutObject`, and `s3:DeleteObject` on their objects.

On Amazon EKS, you can use an IAM role for service accounts (IRSA) instead. Skip the Secret, and follow [Ambient credentials and IRSA](https://github.com/giantswarm/observability-platform/blob/main/docs/OBJECT_STORAGE.md#ambient-credentials-and-irsa). Static keys win over IRSA when both exist.

{{< /tab >}}
{{< tab title="Azure Blob Storage" >}}

Create the Secret with the storage account key:

```sh
kubectl create secret generic observability-platform-object-storage \
  --namespace monitoring \
  --from-literal=AZURE_STORAGE_KEY=<storage-account-key>
```

{{< /tab >}}
{{< /tabs >}}

Static credentials are long-lived. To rotate them, update the Secret and restart the Mimir, Loki, and Tempo pods.

## Set up external access (optional)

Skip this section if users and agents only reach the platform from inside the cluster.

External access goes through a Gateway API Gateway run by [Envoy Gateway](https://gateway.envoyproxy.io/). The platform's routes attach to the Gateway `giantswarm-default` in the `envoy-gateway-system` namespace, on its listener `https`. Keep these names, and the routes need no extra configuration.

Set the hostnames you serve. Leave out the ones of features you don't enable:

```sh
DOMAIN=<domain>
HOSTS="grafana.$DOMAIN observability.$DOMAIN mimir.$DOMAIN write.loki.$DOMAIN tempo.$DOMAIN"
```

### Install Envoy Gateway

Install Envoy Gateway. It brings the Gateway API custom resource definitions:

```sh
helm upgrade --install eg oci://docker.io/envoyproxy/gateway-helm --version 1.9.2 \
  --namespace envoy-gateway-system --create-namespace --wait --timeout 10m
```

Alternatively, set `INSTALL_ENVOY_GATEWAY=true` in the installer's `config.env`.

### Install cert-manager

Skip this step if you bring your own certificate and don't want Grafana backups.

Install cert-manager after Envoy Gateway. cert-manager detects the Gateway API at start-up only:

```sh
helm upgrade --install cert-manager oci://quay.io/jetstack/charts/cert-manager --version v1.21.2 \
  --namespace cert-manager --create-namespace \
  --set crds.enabled=true \
  --set 'extraArgs={--enable-gateway-api}' \
  --wait --timeout 10m
```

Alternatively, set `INSTALL_CERT_MANAGER=true` in the installer's `config.env`.

### Create the Gateway

Create the Gateway with two listeners:

- `https` on port 443, for the platform's routes. It has no hostname, so it serves every hostname of its certificate.
- `http` on port 80, only for the ACME HTTP-01 challenge. Leave it out if you bring your own certificate.

```sh
kubectl apply -f - <<EOF
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: envoy-gateway
spec:
  controllerName: gateway.envoyproxy.io/gatewayclass-controller
---
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: giantswarm-default
  namespace: envoy-gateway-system
spec:
  gatewayClassName: envoy-gateway
  listeners:
    - name: http
      protocol: HTTP
      port: 80
      allowedRoutes:
        namespaces:
          from: Same
    - name: https
      protocol: HTTPS
      port: 443
      tls:
        mode: Terminate
        certificateRefs:
          - kind: Secret
            name: observability-https-tls
      allowedRoutes:
        namespaces:
          from: Selector
          selector:
            matchLabels:
              kubernetes.io/metadata.name: monitoring
EOF
```

Envoy Gateway creates a Service of type `LoadBalancer` for the Gateway. Wait for its address:

```sh
kubectl -n envoy-gateway-system wait --for=condition=Programmed gateway/giantswarm-default --timeout=300s
LB=$(kubectl -n envoy-gateway-system get gateway giantswarm-default -o jsonpath='{.status.addresses[0].value}')
echo "$LB"
```

The `https` listener reports `InvalidCertificateRef` until the certificate Secret exists.

### Create the DNS records

In your DNS provider, point each hostname in `$HOSTS` at the load balancer address in `$LB`. Use a CNAME record for a host name, or an A record for an IP address. A wildcard record `*.<domain>` works too.

Check that each hostname resolves:

```sh
for h in $HOSTS; do dig +short "$h" | head -1; done
```

### Create the TLS certificate

The listener reads its certificate from the Secret `observability-https-tls` in `envoy-gateway-system`. The certificate must cover every hostname in `$HOSTS`.

{{< tabs >}}
{{< tab title="Let's Encrypt with cert-manager" active="true" >}}

Create a ClusterIssuer that solves the HTTP-01 challenge through the Gateway's `http` listener:

```sh
kubectl apply -f - <<EOF
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: <you@example.com>
    privateKeySecretRef:
      name: letsencrypt-account-key
    solvers:
      - http01:
          gatewayHTTPRoute:
            parentRefs:
              - kind: Gateway
                name: giantswarm-default
                namespace: envoy-gateway-system
                sectionName: http
EOF
```

Request a certificate for every hostname:

```sh
kubectl apply -f - <<EOF
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: observability-https-tls
  namespace: envoy-gateway-system
spec:
  secretName: observability-https-tls
  issuerRef:
    kind: ClusterIssuer
    name: letsencrypt
  dnsNames:
$(for h in $HOSTS; do echo "    - $h"; done)
EOF
```

Let's Encrypt validates each hostname once its DNS record resolves. Wait for the certificate:

```sh
kubectl -n envoy-gateway-system wait --for=condition=Ready certificate/observability-https-tls --timeout=600s
```

A wildcard certificate from Let's Encrypt needs a DNS-01 solver. See the [cert-manager ACME documentation](https://cert-manager.io/docs/configuration/acme/dns01/).

{{< /tab >}}
{{< tab title="Your own certificate" >}}

Create the Secret from your certificate and key files:

```sh
kubectl create secret tls observability-https-tls \
  --namespace envoy-gateway-system \
  --cert=<certificate.pem> \
  --key=<key.pem>
```

A wildcard certificate covers one label only. `*.<domain>` doesn't cover `write.loki.<domain>`, so add `write.loki.<domain>` or `*.loki.<domain>` to the certificate.

{{< /tab >}}
{{< /tabs >}}

### Check the Gateway

Check that both listeners are programmed:

```sh
kubectl -n envoy-gateway-system get gateway giantswarm-default \
  -o jsonpath='{range .status.listeners[*]}{.name}{": "}{.conditions[?(@.type=="Programmed")].status}{"\n"}{end}'
```

Each listener shows `True`.

Check that TLS works. The command prints `404`, because no route is attached yet:

```sh
curl -sS -o /dev/null -w '%{http_code}\n' "https://grafana.$DOMAIN/"
```

## Create the Alertmanager config (optional)

By default, the platform routes every alert to a receiver with no integrations. To send alerts to your paging system, create a Secret with your [Alertmanager config](https://prometheus.io/docs/alerting/latest/configuration/):

```sh
kubectl apply -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: alertmanager-config-default
  namespace: monitoring
  labels:
    observability.giantswarm.io/kind: alertmanager-config
    observability.giantswarm.io/tenant: default
stringData:
  alertmanager.yaml: |
    route:
      receiver: webhook
      group_by: [alertname]
    receivers:
      - name: webhook
        webhook_configs:
          - url: https://example.com/alerts
EOF
```

- `observability.giantswarm.io/tenant` holds the tenant the config applies to. The default tenant is `default`.
- `alertmanager.yaml` holds the full Alertmanager config.
- Every other key ending in `.tmpl` holds a notification template.

The platform loads the Secret after the install, and reloads it on every change. During the install, set `defaultAlertmanagerConfig.enabled: false` in your values.

## Prepare the Grafana database

Grafana stores its data in PostgreSQL, run by the [CloudNativePG](https://cloudnative-pg.io/) (CNPG) operator. The installer installs the CNPG operator and creates Grafana's secret key by default. You don't need to do anything, unless one of these applies:

- **Your cluster already runs a CNPG operator.** Two CNPG operators on one cluster conflict. Set `INSTALL_CNPG=false` in the installer's `config.env`. The existing operator must watch the `monitoring` namespace.
- **You want Grafana backups.** Backups need cert-manager, the barman-cloud plugin, the `grafana-postgresql` bucket, and an Amazon S3 or S3-compatible store. Set `INSTALL_CERT_MANAGER=true`, unless you installed cert-manager above, and `INSTALL_PLUGIN_BARMAN_CLOUD=true`.

## Next steps

Your cluster is ready. [Install the platform]({{< relref "/overview/observability/standalone/install" >}}).

If you need help with the setup, contact your Giant Swarm account engineer. For sharing any secret with us, read [Sharing secrets with our team]({{< relref "/overview/security/sharing-secrets" >}}) first.
