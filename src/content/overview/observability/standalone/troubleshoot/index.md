---
title: Troubleshoot the standalone Observability Platform
linkTitle: Troubleshooting
diataxis_content_type: how-to-guide
description: Find and fix the common failures of the standalone Giant Swarm Observability Platform, from install script errors to pending volumes, certificates, and rejected agent pushes.
weight: 40
menu:
  principal:
    identifier: overview-observability-standalone-troubleshoot
    parent: overview-observability-standalone
last_review_date: 2026-12-31
owner:
  - https://github.com/orgs/giantswarm/teams/team-moose
user_questions:
  - Why does the standalone Observability Platform install script stop with an error?
  - Why did the install script turn off a feature of the standalone Observability Platform?
  - Why do the volumes of the standalone Observability Platform stay pending?
  - Why does a HorizontalPodAutoscaler of the standalone Observability Platform show unknown targets?
  - Why doesn't the Gateway of the standalone Observability Platform serve HTTPS?
  - Why does the standalone Observability Platform reject an agent push?
---

This guide lists the common failures of the standalone Observability Platform, with the check and the fix for each one. It follows the order of the [install]({{< relref "/overview/observability/standalone/install" >}}): the install script first, then the pods, the Gateway, and the agents.

## The install script stops with an error

The install script checks its configuration and the cluster before it changes anything. When a check fails, the script prints `error:` and a message, then stops. The Windows install script, `install.ps1`, prints the same messages.

| Message | Fix |
| --- | --- |
| `config file <path> not found` | Point `LOCAL_CONFIG` at your copy of `config.env`. |
| `kubectl not found` or `helm not found` | Install the tool on the installer machine. |
| `cannot reach the cluster of context <context>` | Set `KUBE_CONTEXT` to a context that reaches the cluster API. |
| `<TOGGLE> must be true or false, not '<value>'` | Set the toggle to `true` or `false`. |
| `GATEWAY_OVERLAY must be kind or base, not '<value>'` | Set `GATEWAY_OVERLAY` to `base` on a cluster with load balancers. |
| `values file <path> not found` | Fix the path in `PLATFORM_VALUES`. Relative paths start at the installer folder. |
| `CREATE_TLS_SECRET=true needs DEPLOY_JWT_ISSUER=true` | Set `CREATE_TLS_SECRET=false` and bring your own certificate. Both toggles are for tests only. |
| `CREATE_GATEWAY=true needs Envoy Gateway` | Set `INSTALL_ENVOY_GATEWAY=true`, or install Envoy Gateway first. |
| `INSTALL_PLUGIN_BARMAN_CLOUD=true needs cert-manager` | Set `INSTALL_CERT_MANAGER=true`, or install cert-manager first. |
| `INSTALL_CNPG=false needs a CNPG operator` | Set `INSTALL_CNPG=true`, or install a CloudNativePG (CNPG) operator first. |
| `CREATE_GRAFANA_SECRET_KEY=false needs the Secret grafana-secret-key in monitoring` | Set `CREATE_GRAFANA_SECRET_KEY=true`, or create the Secret first. |
| `cannot read oci://gsociprivate.azurecr.io/charts/giantswarm/observability-platform <version>: run helm registry login gsociprivate.azurecr.io, or check the version` | Run `helm registry login gsociprivate.azurecr.io`, then check `PLATFORM_CHART_VERSION`. |

Fix the cause, then run the install script again. The script is safe to run again.

## The install script turns off a feature

The install script turns off a feature whose prerequisites the cluster lacks. It prints a `note:` line for each one and goes on with the install.

| Note | Fix |
| --- | --- |
| `the cluster serves no Envoy Gateway CRDs` | Set `INSTALL_ENVOY_GATEWAY=true`, or install Envoy Gateway. The Grafana route, the agent write routes, and the Observability Platform API need it. |
| `the cluster serves no barman-cloud ObjectStore CRD` | Set `INSTALL_PLUGIN_BARMAN_CLOUD=true`. The plugin needs cert-manager: set `INSTALL_CERT_MANAGER=true` when the cluster doesn't run it. |
| `DEPLOY_JWT_ISSUER=false and <file> trusts the local issuer` | Set your own OIDC issuer under `observability-platform-api.auth.jwt.providers` in your values. |

Run the install script again to turn the feature on.

## Helm stops on a values error

The platform chart checks your values before Helm installs it. Each message names the value to fix:

- `global.objectStorage.backend is ""`: set `global.objectStorage.backend` to `s3` or `azure`.
- `global.objectStorage.s3.endpoint is empty`: set the endpoint of your store, as `host[:port]` without a scheme.
- `global.objectStorage.azure.accountName is empty`: set the name of your Azure storage account.
- `the cluster serves no postgresql.cnpg.io/v1 Cluster`: install the CNPG operator. Set `INSTALL_CNPG=true`.
- `the Secret grafana-secret-key is missing`: create the Secret. Set `CREATE_GRAFANA_SECRET_KEY=true`.

The chart also rejects an object storage endpoint with a scheme, such as `https://s3.example.com`.

## Pods don't start

List the pods and their status:

```sh
kubectl get pods --namespace monitoring
```

On a first install, Grafana restarts for a minute or two, until its database is ready.

### Volumes stay pending

Mimir, Loki, and Tempo keep data on volumes. Each volume has a PersistentVolumeClaim (PVC). A PVC stays `Pending` when no default StorageClass exists, or when the StorageClass names the wrong provisioner. Check that one StorageClass shows `(default)`:

```sh
kubectl get storageclass
```

Read the events of a pending PVC. They show the real error:

```sh
kubectl describe pvc <pvc-name> --namespace monitoring
```

On Amazon EKS, the provisioner of the EBS CSI driver is `ebs.csi.aws.com`. `ebs.csi.eks.amazonaws.com` belongs to EKS Auto Mode.

### Components fail to reach object storage

Mimir, Loki, and Tempo read their object storage credentials from the Secret `observability-platform-object-storage` in `monitoring`. When no credential source works, the components send anonymous requests, and the store rejects them:

- Tempo fails at startup, on its bucket check.
- Mimir and Loki log access-denied errors.

Check that the Secret exists and holds the right keys:

- On Amazon S3 and S3-compatible stores, the keys are `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`.
- On Azure Blob Storage, the key is `AZURE_STORAGE_KEY`.

After you change the Secret, restart the Mimir, Loki, and Tempo pods. On Amazon EKS with IRSA, static keys in the Secret win over the IAM role.

Mimir and Loki also exit with `the endpoint must not prefixed with the bucket name` when the first label of the endpoint equals a bucket name. With the bucket `loki`, the endpoint `loki.storage.internal` fails. Rename the bucket or use another endpoint.

## A HorizontalPodAutoscaler shows unknown targets

The platform scales each component with a HorizontalPodAutoscaler (HPA). An HPA reads its metrics from the `metrics.k8s.io` API. Check the targets:

```sh
kubectl get hpa --namespace monitoring
```

A target of `<unknown>` has one of two causes:

- **The metrics API is missing.** `kubectl top nodes` fails. Install [metrics-server](https://github.com/kubernetes-sigs/metrics-server). `error: Metrics API not available` means metrics-server isn't serving yet: it takes 15 to 30 seconds after the rollout.
- **The HPA names a workload that doesn't exist.** The HPA shows `0` replicas.

Print the reason of each HPA:

```sh
kubectl get hpa --namespace monitoring -o jsonpath='{range .items[*]}{.metadata.name}{": "}{.status.conditions[?(@.type=="AbleToScale")].reason}{"\n"}{end}'
```

`FailedGetScale` means a broken workload reference. `ReadyForNewScale` and `ScaleDownStabilized` mean the HPA works.

## The Gateway doesn't serve HTTPS

These checks apply to the Gateway `giantswarm-default` in `envoy-gateway-system`. The [Gateway guide](https://github.com/giantswarm/observability-platform/blob/main/docs/GATEWAY.md#troubleshooting) has more detail.

### The Gateway has no address

Read the Service that Envoy Gateway created for the Gateway:

```sh
kubectl -n envoy-gateway-system get svc -l gateway.envoyproxy.io/owning-gateway-name=giantswarm-default
kubectl -n envoy-gateway-system describe svc -l gateway.envoyproxy.io/owning-gateway-name=giantswarm-default
```

`EXTERNAL-IP` shows `<pending>` while your cloud creates the load balancer. The Service events show the errors of your cloud. A Gateway that the install script created with `GATEWAY_OVERLAY=kind` gets no load balancer: set `GATEWAY_OVERLAY=base` and run the install script again.

### The `https` listener isn't programmed

The listener reports `InvalidCertificateRef` while its certificate Secret doesn't exist. The Gateway from [Install the prerequisites]({{< relref "/overview/observability/standalone/install-prerequisites" >}}) reads the Secret `observability-https-tls`. The Gateway that `CREATE_GATEWAY` creates reads the Secret `local-https-tls`. Create the Secret that your Gateway names, in `envoy-gateway-system`.

### The certificate stays not ready

Read the ACME challenge of cert-manager:

```sh
kubectl -n envoy-gateway-system get certificaterequest,order,challenge
kubectl -n envoy-gateway-system describe challenge
```

- **`no such host` or a DNS error**: the DNS record doesn't resolve yet. Cluster DNS caches the missing record for a few minutes. cert-manager retries.
- **`connection refused` or a timeout on port 80**: the Gateway's `http` listener is missing or isn't programmed.
- **No `HTTPRoute` in `envoy-gateway-system` during the challenge**: cert-manager runs without `--enable-gateway-api`, or started before the Gateway API custom resource definitions existed. Restart cert-manager:

  ```sh
  kubectl -n cert-manager rollout restart deploy/cert-manager
  ```

### A route isn't accepted

Check that the agent write routes attach to the Gateway:

```sh
kubectl get httproute/mimir-gateway httproute/loki-gateway httproute/tempo-https grpcroute/tempo-grpc \
  -n monitoring -o custom-columns='ROUTE:.metadata.name,PARENT:.status.parents[*].parentRef.name,LISTENER:.status.parents[*].parentRef.sectionName,ACCEPTED:.status.parents[*].conditions[?(@.type=="Accepted")].status'
```

Every route shows `True` under `ACCEPTED`. Otherwise:

- `NoMatchingParent` means no listener of the Gateway has the name in `sectionName`.
- `NotAllowedByListeners` means the listener doesn't accept routes from the `monitoring` namespace.

## The platform rejects an agent push

Agents push data through the agent write routes, with the `username` and `password` of an AgentCredential. The HTTP status code points at the cause:

| Status | Cause | Fix |
| --- | --- | --- |
| `400` | The request has no `X-Scope-OrgID` header. Over gRPC, Tempo answers `no org id`. | Name the tenant in the `X-Scope-OrgID` header. |
| `401` | The credential is wrong, or it belongs to another backend. The Observability Platform API answers `401` to every AgentCredential. | Use the credential of the backend you push to, on its agent write route. |
| `500` | The backend has no AgentCredential yet. | Create an AgentCredential for that backend. |

## Grafana backups fail

Check the backup conditions of Grafana's database:

```sh
kubectl get cluster.postgresql.cnpg.io grafana-postgresql -n monitoring \
  -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
```

`ContinuousArchiving` and `LastBackupSucceeded` show `True` when backups work. To find the reason of a failure, follow [Check that backups work](https://github.com/giantswarm/observability-platform/blob/main/docs/GRAFANA_DATABASE.md#check-that-backups-work).

## Get help

If a failure isn't on this page, contact your Giant Swarm account engineer. For sharing any secret with us, read [Sharing secrets with our team]({{< relref "/overview/security/sharing-secrets" >}}) first.
