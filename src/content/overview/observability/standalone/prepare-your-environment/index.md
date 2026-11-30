---
title: Prepare your environment for the standalone Observability Platform
linkTitle: Prepare your environment
diataxis_content_type: reference
description: Kubernetes cluster, registry, object storage, DNS, ingress, and egress requirements to prepare before you install the standalone Giant Swarm Observability Platform.
weight: 10
mermaid: true
menu:
  principal:
    identifier: overview-observability-standalone-prepare-your-environment
    parent: overview-observability-standalone
last_review_date: 2026-11-30
owner:
  - https://github.com/orgs/giantswarm/teams/team-atlas
user_questions:
  - What do I need to prepare before I install the standalone Observability Platform?
  - How big a cluster does the standalone Observability Platform need?
  - Which container and Helm chart registries does the standalone Observability Platform pull from?
  - Which object storage buckets does the standalone Observability Platform need, and how big do they get?
  - Which DNS records does the standalone Observability Platform need?
  - Does the standalone Observability Platform support wildcard DNS records and certificates?
  - Which inbound and outbound network access does the standalone Observability Platform need?
---

The standalone Observability Platform runs in a Kubernetes cluster you own and stores its data in object storage you own. This page lists what to prepare in your environment before the install: the cluster, the machine that runs the installer, registries, object storage, DNS, certificates, and network access.

Every item here is infrastructure on your side. The platform components and their configuration come later, in the install.

## At a glance

Prepare these items:

1. A [Kubernetes cluster](#kubernetes-cluster) with a default StorageClass and metrics-server.
2. An [installer machine](#installer-machine) with `kubectl` and `helm`, and `cluster-admin` access.
3. Access to the [container image and Helm chart registries](#registries).
4. Five or six [object storage buckets](#object-storage) and credentials for them.
5. A [base domain and DNS records](#dns-records), if you expose the platform outside the cluster.
6. A [TLS certificate](#tls-certificate) for those DNS names.
7. A [load balancer for ingress](#ingress) on port 443.
8. [Egress](#egress) from the cluster to the registries, the object storage, and your alert receivers.
9. An [OIDC issuer](#identity-provider-optional), if users or agents outside the cluster query the platform.

The diagram shows what you provide in blue, what Giant Swarm provides in orange, and the network paths between them.

<!-- vale off -->
{{< mermaid >}}
flowchart LR
  clients["Users and agents<br/>outside the cluster"]
  installer["Installer machine<br/>kubectl, helm"]

  subgraph customer["Your environment"]
    dns["DNS records<br/>under #lt;domain#gt;"]
    lb["Load balancer<br/>TCP 443"]
    subgraph cluster["Kubernetes cluster"]
      platform["Observability Platform<br/>(monitoring namespace)"]
    end
    storage["Object storage<br/>buckets"]
    oidc["OIDC issuer"]
    receivers["Alert receivers"]
  end

  registries["Giant Swarm registries<br/>gsoci.azurecr.io<br/>gsociprivate.azurecr.io"]

  clients -- "HTTPS" --> dns
  dns --> lb
  lb --> platform
  installer -- "Kubernetes API" --> cluster
  installer -- "Helm charts" --> registries
  cluster -- "Images" --> registries
  platform -- "HTTPS" --> storage
  platform -- "HTTPS" --> oidc
  platform -- "Alerts" --> receivers

  classDef customerNode fill:#bfdbfe,stroke:#2563eb,color:#1e3a8a
  classDef gsNode fill:#F17130,stroke:#c4571f,color:#ffffff
  class dns,lb,storage,oidc,receivers,installer customerNode
  class platform,registries gsNode
  style customer fill:#eff6ff,stroke:#2563eb,color:#1e3a8a
  style cluster fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
{{< /mermaid >}}
<!-- vale on -->

## Kubernetes cluster

The platform runs in any conformant Kubernetes cluster, managed or self-managed. Giant Swarm has verified it on Kubernetes 1.36 and Amazon EKS 1.36.

The cluster needs:

- **Three availability zones**, with at least one node in each.
- **A default StorageClass** backed by a working CSI driver. Mimir, Loki, and Tempo keep data on persistent volumes. On a multi-zone cluster, use `volumeBindingMode: WaitForFirstConsumer`, so each volume lands in the zone of its pod.
- **metrics-server**, or another provider of the `metrics.k8s.io` API. The platform scales with HorizontalPodAutoscalers, which read that API. If it's missing, install [metrics-server](https://github.com/kubernetes-sigs/metrics-server).
- **Cluster DNS** served by a Service named `kube-dns` in `kube-system`. Tell your account engineer if your cluster uses another name.
- **A free `monitoring` namespace**. The platform installs there only.

### Cluster size

Pick the profile that matches your data volume. The default install fits the minimum profile.

At rest, the platform requests 5.2 vCPU and 36.9 GiB of memory. The remaining capacity absorbs ingest and query load.

| Profile | Minimum | Recommended | High volume |
| --- | --- | --- | --- |
| **Nodes** | 3, one per availability zone | 6, two per availability zone | 9, three per availability zone |
| **CPU per node** | 4 vCPU | 8 vCPU | 16 vCPU |
| **Memory per node** | 16 GiB | 32 GiB | 64 GiB |
| **Node disk per node** | 50 GiB | 100 GiB | 100 GiB |
| **Metrics** | Up to 1 million series / 20,000 samples/sec | Up to 5 million series / 100,000 samples/sec | Up to 20 million series / 350,000 samples/sec |
| **Logs** | Up to 30 GB/day | Up to 150 GB/day | Up to 500 GB/day |
| **Traces** | Up to 2,000 spans/sec | TBD | TBD |

### Check the cluster

Check that a default StorageClass exists. One class must show `(default)` next to its name:

```sh
kubectl get storageclass
```

Check that the metrics API serves. The command prints CPU and memory per node:

```sh
kubectl top nodes
```

Check that the DNS Service exists:

```sh
kubectl get service kube-dns --namespace kube-system
```

## Installer machine

The installer runs on a workstation or a CI runner. That machine needs:

- **Operating system**: Linux or macOS with bash, or Windows with PowerShell 5.1 or later.
- **[`kubectl`](https://kubernetes.io/docs/tasks/tools/)**, with a kubeconfig that reaches the cluster API.
- **[`helm`](https://helm.sh/docs/intro/install/)** 3.8 or later, for OCI chart support.
- **`cluster-admin`** on the cluster. The install creates custom resource definitions and cluster-wide RBAC.
- **HTTPS access** to the Helm chart registries in [Registries](#registries).
- **Registry credentials** for `gsociprivate.azurecr.io`. Giant Swarm gives them to you.

Check your access. The command must print `yes`:

```sh
kubectl auth can-i '*' '*' --all-namespaces
```

## Registries

The installer machine pulls Helm charts. The cluster nodes pull container images. Both connect over HTTPS on port 443.

### Helm chart registries

The installer machine pulls charts from these registries:

| Registry | Serves | Credentials | Needed |
| --- | --- | --- | --- |
| `gsociprivate.azurecr.io` | The Observability Platform chart | Yes, from Giant Swarm | Always |
| `gsoci.azurecr.io` | Giant Swarm operator charts | No | Always |
| `docker.io` | The Envoy Gateway chart | No | When the installer installs Envoy Gateway |
| `quay.io` | The cert-manager chart | No | When the installer installs cert-manager |

### Container image registries

The cluster nodes pull images from these registries:

| Registry | Serves | Credentials | Needed |
| --- | --- | --- | --- |
| `gsoci.azurecr.io` | All Observability Platform images | No | Always |
| `docker.io` | Envoy Gateway images | No | When the installer installs Envoy Gateway |
| `quay.io` | cert-manager images | No | When the installer installs cert-manager |

The cluster needs no image pull secret.

A registry cache or proxy in front of these registries works too. For examples on Giant Swarm clusters, see the [Zot registry cache]({{< relref "/tutorials/registry/zot" >}}) and the [cluster proxy settings]({{< relref "/reference/platform-api/cluster-apps/cluster#connectivity" >}}).

## Object storage

The platform stores metrics, logs, and traces in object storage. It supports Amazon S3, S3-compatible stores, and Azure Blob Storage. The platform doesn't create buckets: create them before the install.

### Buckets

Create these private buckets. On Azure Blob Storage, a bucket is a container in one storage account.

| Bucket | Holds | Expected size |
| --- | --- | --- |
| `mimir-blocks` | Metrics | Largest bucket. See [Bucket size](#bucket-size). |
| `mimir-alertmanager` | Alertmanager state | Under 1 GiB |
| `mimir-ruler` | Recording and alerting rules | Under 1 GiB |
| `loki` | Logs | Large. See [Bucket size](#bucket-size). |
| `tempo` | Traces | Large. See [Bucket size](#bucket-size). |
| `grafana-postgresql` | Grafana database backups, kept 30 days. Optional, Amazon S3 and S3-compatible stores only. | A few GiB |

You can pick other names. Amazon S3 bucket names are global, so add a prefix there, for example `<company>-mimir-blocks`. You give the names to the installer.

### Bucket size

The size of the `mimir-blocks`, `loki`, and `tempo` buckets grows with your ingest volume and your retention. The platform sets no retention by default, so data stays until you set a retention period or a lifecycle rule.

Daily growth, estimated for each profile:

| Profile | Minimum | Recommended | High volume |
| --- | --- | --- | --- |
| **`mimir-blocks`** | About 3 GB/day | About 13 GB/day | About 45 GB/day |
| **`loki`** | About 6 GB/day | About 30 GB/day | About 100 GB/day |

The estimates assume about 1.5 bytes per stored metric sample and a log compression ratio of about five to one. Trace storage depends on span size; measure it on your own traffic. Multiply the daily growth by your retention in days to size the buckets.

### Bucket settings

Configure each bucket with:

- **Public access**: blocked.
- **Transport**: HTTPS only, TLS 1.2 or later.
- **Redundancy**: zone-redundant, if your data must survive a zone outage.
- **Encryption at rest**: optional. Server-side encryption works.

### Credentials

The platform needs read and write access to every bucket. Prepare one of these:

- **Static credentials**: an access key on Amazon S3 or an S3-compatible store, or a storage account key on Azure Blob Storage.
- **Workload identity**: an IAM role for service accounts (IRSA) on Amazon EKS, or a managed identity on Azure.

On Amazon S3, grant `s3:ListBucket` on the buckets, and `s3:GetObject`, `s3:PutObject`, and `s3:DeleteObject` on their objects.

## DNS records

The platform exposes each feature on its own hostname under one base domain. Pick a base domain you control, for example `observability.example.com`. Create a DNS record for each feature you enable, pointing at the [load balancer](#ingress):

| Hostname | Serves |
| --- | --- |
| `grafana.<domain>` | Grafana for your users |
| `observability.<domain>` | The Observability Platform API: reads and writes with an OIDC token |
| `mimir.<domain>` | Metrics push from agents |
| `write.loki.<domain>` | Logs push from agents |
| `tempo.<domain>` | Traces push from agents, over HTTP and gRPC |

A wildcard record `*.<domain>` works. It also resolves `write.loki.<domain>`, as long as no other record exists under `loki.<domain>`.

Without external access, the platform needs no DNS record. Grafana is then reachable through `kubectl port-forward` only.

## TLS certificate

The platform serves every hostname over HTTPS. Prepare a certificate that covers each hostname you created in [DNS records](#dns-records).

Wildcard certificates work, with one limit: a wildcard covers one label only. `*.<domain>` doesn't cover `write.loki.<domain>`. Add `write.loki.<domain>` or `*.loki.<domain>` to the certificate.

You can bring your own certificate, or issue it in the cluster with cert-manager and an ACME issuer such as Let's Encrypt. A wildcard from Let's Encrypt needs the DNS-01 challenge.

## Ingress

External access reaches the platform through one load balancer in front of the cluster. The load balancer needs:

- **Type**: a Kubernetes Service of type `LoadBalancer`, or an equivalent that forwards TCP to the cluster.
- **Port 443**: TCP, open to your users and agents. HTTPS and gRPC both use this port.
- **Port 80**: TCP, only for the ACME HTTP-01 challenge.
- **TLS pass-through**. The platform terminates TLS in the cluster.

Without external access, the platform needs no ingress.

## Egress

Allow outbound traffic from the cluster nodes to these destinations, over HTTPS on port 443:

| Destination | Used for | Needed |
| --- | --- | --- |
| The image registries in [Container image registries](#container-image-registries) | Image pulls | Always |
| Your object storage endpoint, for example `s3.<region>.amazonaws.com` or `<account>.blob.core.windows.net` | Data storage | Always |
| `sts.<region>.amazonaws.com` | Workload identity on Amazon EKS | With IRSA |
| Your alert receivers, such as a paging system or a webhook | Alert delivery | With alert routing |
| Your OIDC issuer's JWKS URI | Token validation | With the Observability Platform API |
| Your ACME server, for example `acme-v02.api.letsencrypt.org` | Certificate issuing | With cert-manager and ACME |
| `grafana.com` | Grafana update checks | Optional |

The installer machine needs egress to the [Helm chart registries](#helm-chart-registries) and to the cluster API.

## Identity provider (optional)

The Observability Platform API accepts reads and writes from outside the cluster. Every request carries a token from an OIDC issuer you trust. Prepare:

- **An OIDC issuer**, such as your company's identity provider.
- **Its issuer URL and JWKS URI**, reachable from the cluster.

Agents that only push data don't need an OIDC issuer. They authenticate with credentials that the platform creates.

## Provider guidance {#provider-guidance}

{{< tabs >}}
{{< tab title="Amazon EKS" active="true" >}}

See [EKS_CLUSTER.md](https://github.com/giantswarm/observability-platform/blob/main/docs/EKS_CLUSTER.md) for a full cluster setup.

- **Nodes**: 3 × `m6i.xlarge` or `t3.xlarge`, one per availability zone.
- **CSI driver**: install the `aws-ebs-csi-driver` add-on. Its IAM role needs the `AmazonEBSCSIDriverPolicy` policy.
- **StorageClass**: create a `gp3` class with provisioner `ebs.csi.aws.com` and mark it as default. The built-in `gp2` class isn't the default on EKS 1.30 and later.
- **Metrics server**: install the `metrics-server` add-on.
- **DNS service**: `kube-dns`. No change needed.
- **Workload identity**: enable the cluster's OIDC provider to use IRSA.

Create the `gp3` StorageClass:

```sh
kubectl apply -f - <<'EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  encrypted: "true"
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
EOF
```

{{< /tab >}}
{{< tab title="Azure AKS" >}}

- **Nodes**: 3 × `Standard_D4s_v5`, spread over zones 1, 2, and 3.
- **CSI driver**: the Azure Disk CSI driver ships with AKS. No change needed.
- **StorageClass**: the built-in `default` class is the default. It uses zone-redundant Standard SSD (`StandardSSD_ZRS`) with `WaitForFirstConsumer`. Use `managed-csi-premium` for Premium SSD.
- **Metrics server**: ships with AKS. No change needed.
- **DNS service**: `kube-dns`. No change needed.
- **Storage account**: StorageV2, Hot access tier, minimum TLS version 1.2.

Create a node pool across three zones:

```sh
az aks nodepool add \
  --resource-group <resource-group> \
  --cluster-name <cluster> \
  --name observability \
  --node-count 3 \
  --node-vm-size Standard_D4s_v5 \
  --zones 1 2 3
```

{{< /tab >}}
{{< /tabs >}}

## Next steps

Install the platform with the [observability-platform installation guide](https://github.com/giantswarm/observability-platform/blob/main/docs/INSTALL.md).

If you need help with the setup, contact your Giant Swarm account engineer. For sharing any secret with us, read [Sharing secrets with our team]({{< relref "/overview/security/sharing-secrets" >}}) first.
