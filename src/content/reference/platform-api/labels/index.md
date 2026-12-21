---
linkTitle: K8s labels
title: Kubernetes resource labels reference
diataxis_content_type: reference
description: Overview of Kubernetes resource labels used by Giant Swarm, and their meaning.
menu:
  principal:
    parent: reference-platform-api
    identifier: reference-platform-api-labels
weight: 500
owner:
  - https://github.com/orgs/giantswarm/teams/team-honeybadger
last_review_date: 2026-12-21
user_questions:
  - What's the meaning of a specific Kubernetes resource label?
---

**Notice:** Labels on Kubernetes resources are set by many different parties, and for various reasons. In this overview we explain our reasons for using a relevant set of labels, and which values or value format is expected. If you are missing information, please consult upstream documentation  from Kubernetes etc., or ask a Giant Swarm contact for more information. Also check our corresponding [annotations]({{< relref "/reference/platform-api/annotations" >}}) reference page.

**Note:** Several labels on this page (those starting with `app-operator.giantswarm.io/` or referencing the `App` custom resource) apply to the legacy Giant Swarm `App` CR, which is being phased out in favor of Flux HelmRelease. For HelmRelease, see the [upstream Flux labels and annotations reference](https://fluxcd.io/flux/components/helm/helmreleases/) and [App management]({{< relref "/overview/fleet-management/app-management" >}}).

As an additional source, our Go library [k8smetadata](https://github.com/giantswarm/k8smetadata) contains a list of labels and annotations that we use in our Go code.

Common Kubernetes labels are explained on the upstream documentation page [Well-Known Labels, Annotations and Taints](https://kubernetes.io/docs/reference/labels-annotations-taints/).

### app.giantswarm.io/deployment

Set by cluster-manager on every resource of an app deployment it creates in an organization namespace: the Flux `HelmRelease`, its `OCIRepository`, and the deployment's values and registry pull Secrets. The value is the name of the deployment's `HelmRelease`.

cluster-manager overwrites or deletes a Secret of a deployment only if the Secret carries this label with the deployment's name.

### app.giantswarm.io/kind

Set on ConfigMap and Secret resources in management clusters for Grafana, to indicate how to use the according resource.

### app-operator.giantswarm.io/version

Labels in the form `OPERATOR_NAME.giantswarm.io/version` are used to specify the operator that should reconcile the resource, including the specific version.

If the operator name is `app-operator`, the label is `app-operator.giantswarm.io/version`. The value of the label is a Semantic Versioning (SemVer) version number. The special value `0.0.0` means that the resource is handled by the "unique" operator, which is an instance of the operator deployed to the `giantswarm` namespace of the cluster.

More information: [Source](https://github.com/giantswarm/k8smetadata/blob/v0.24.0/pkg/label/version.go#L7)

### app-operator.giantswarm.io/watching

The label of the format `OPERATOR_NAME.giantswarm.io/watching` is used on ConfigMap and Secret resources to enable the operator to watch the resource. The operator name is the name of the operator that should watch the resource. If the operator name is `app-operator`, the label is `app-operator.giantswarm.io/watching`. The value of the label must be `true`.

More information: [Source](https://github.com/giantswarm/k8smetadata/blob/v0.24.0/pkg/label/app.go#L5)

### application.giantswarm.io/branch

Name of the branch of the source repository providing the app/chart the resource is part of. In production applications built from the default branch, the value is expected to be `HEAD`.

### application.giantswarm.io/catalog

Used on [AppCatalogEntry]({{< relref "/reference/platform-api/crd/appcatalogentries.application.giantswarm.io.md" >}}) resources, to indicate which catalog it's associated with. The value is the name of the Catalog resource.

### application.giantswarm.io/commit

The commit SHA representing the state of the source repository providing the app/chart the resource is part of. The value is expected to be 40 characters long.

### application.giantswarm.io/catalog-type

Used on [Catalog]({{< relref "/reference/platform-api/crd/catalogs.application.giantswarm.io.md" >}}) resources and on [AppCatalogEntry]({{< relref "/reference/platform-api/crd/appcatalogentries.application.giantswarm.io.md" >}}) resources to indicate the type of source for this catalog or app. Value is either `stable`, `test`, or `community`.

More information: [Source](https://github.com/giantswarm/k8smetadata/blob/v0.24.0/pkg/label/catalog.go#L9)

### application.giantswarm.io/catalog-visibility

Used on Catalog resources to indicate the target audience of the catalog. Value is `public` (deployed to `default` namespace) or `internal` (deployed to `giantswarm` namespace).

More information: [Source](https://github.com/giantswarm/k8smetadata/blob/v0.24.0/pkg/label/catalog.go#L13)

### application.giantswarm.io/team

Name of the Giant Swarm team responsible for the application.

### chart-operator.giantswarm.io/version

Labels in the form `OPERATOR_NAME.giantswarm.io/version` are used to specify the operator that should reconcile the resource, including the specific version.

If the operator name is `chart-operator`, the label is `chart-operator.giantswarm.io/version`. The value of the label is a SemVer version number. The special value `0.0.0` means that the resource is handled by the "unique" operator, which is an instance of the operator deployed to the `giantswarm` namespace of the cluster.

More information: [Source](https://github.com/giantswarm/k8smetadata/blob/v0.24.0/pkg/label/version.go#L13)

### cluster-apps-operator.giantswarm.io/watching

The label of the format `OPERATOR_NAME.giantswarm.io/watching` is used on resources to enable the operator to watch the resource. The operator name is the name of the operator that should watch the resource. If the operator name is `cluster-apps-operator`, the label is `cluster-apps-operator.giantswarm.io/watching`. The value of the label must be `true`.

More information: [Source](https://github.com/giantswarm/k8smetadata/blob/v0.24.0/pkg/label/app.go#L9)

### giantswarm.io/cluster

Used on a variety of resources to associate the resource with a specific cluster. The value is the name of the cluster.

### giantswarm.io/machine-pool

Associates the resource or the node with a node pool, using the name of the node pool as the value.

### giantswarm.io/managed-by

Defines which operator is in charge of the resource. Common examples:

- `rbac-operator` on RBAC resources indicates that the operator created these and will reconcile/delete them.
- `flux` on an app resource indicates that Flux reconciles the application.
- A bundle name on an `App` resource indicates that a bundle has installed the App.

<!--
- TODO Found on various resources in MC and WC. Value differs.
    - E. g. `rbac-operator` on RBAC resources indicates that rbac-operator created these and will reconcile/delete them.
    - Value `flux` on an App resource indicates that the App is reconciled by Flux.
    - Name of a bundle on an App resource indicates that the App has been installed by a bundle.
-->

### giantswarm.io/organization

An organization is a key concept in the Giant Swarm platform, used to isolate [tenants]({{< relref "/overview/fleet-management/multi-tenancy" >}}). This label is used on a variety of resources to associate them with one organization. The value is the name of the organization.

### giantswarm.io/prevent-deletion

Can be set on certain resource types to prevent deletion. See [Prevent accidental deletion of resources]({{< relref "/tutorials/fleet-management/deletion-prevention" >}}).

### giantswarm.io/service-type

Description pending

<!--
- TODO Found on various resources in management and workload clusters.
- [`fmt`](https://github.com/giantswarm/fmt/blob/278eb4b3318c454e50f24413e7ef2250159f28d6/kubernetes/annotations_and_labels.md?plain=1#L49) has an explanation.
Value is mostly `managed`
- also found occurrence `manual` in an [ops recipe](https://github.com/giantswarm/giantswarm/blob/0d16eb4ebb0440608bb1bfd0636d34afa6352cc6/content/docs/support-and-ops/ops-recipes/cilium-rate-limit-issue.md?plain=1#L39).
- Value `system` is also documented.
- Example use: [PrometheusRule](https://github.com/giantswarm/prometheus-rules/blob/d440f5cc724d9ad2fe4c7f85c9f0b54090a6858e/helm/prometheus-rules/templates/recording-rules/gs-managed-app-deployment-status.rules.yml#L16) - Here it seems to be used to differentiate workloads managed by Giant Swarm from other workloads.
-->

### giantswarm.io/service-priority

Used on cluster-related resources to indicate the [service priority]({{< relref "/tutorials/fleet-management/cluster-management/labelling-workload-clusters#service-priority" >}}), which means the relative importance in general, of the cluster.

### observability.giantswarm.io/logging

Set on the Cluster resource to control log collection via Loki. The default value `true` means that logging is enabled. Setting it to `false` disables logging for the entire cluster.

The legacy label `giantswarm.io/logging` is still accepted during the migration period.

### observability.giantswarm.io/monitoring

Set on the Cluster resource with the value `false` to disable the gathering of Prometheus metrics for the entire cluster, preventing deployment of Prometheus for this cluster.

The legacy label `giantswarm.io/monitoring` is still accepted during the migration period.

### observability.giantswarm.io/network-monitoring

Set on the Cluster resource to opt in to network traffic monitoring. When set to `true`, the platform deploys eBPF-based network flow collection on the cluster to expose cross-AZ and egress traffic metrics in Grafana. Disabled by default. See the [network monitoring tutorial]({{< relref "/tutorials/observability/network-monitoring" >}}).

The legacy label `giantswarm.io/network-monitoring` is still accepted during the migration period.

### observability.giantswarm.io/tracing

Set on the Cluster resource to control distributed tracing support in Grafana. The default value `true` means tracing is enabled for the cluster. Setting it to `false` disables tracing data sources for that cluster.

The legacy label `giantswarm.io/tracing` is still accepted during the migration period.

### policy.giantswarm.io/allow-dns

Set to `"true"` on a namespace to allow egress to the cluster DNS under the [clusterwide deny]({{< relref "/tutorials/connectivity/network-policies" >}}). It only adds allowed traffic, and takes effect within about a minute in namespaces that already have their own deny policy.

### policy.giantswarm.io/allow-ingress-controller

Set to `"true"` on a namespace to allow ingress from Envoy Gateway under the [clusterwide deny]({{< relref "/tutorials/connectivity/network-policies" >}}). It only adds allowed traffic, and takes effect within about a minute in namespaces that already have their own deny policy.

### policy.giantswarm.io/allow-kube-apiserver

Set to `"true"` on a namespace to allow egress to the Kubernetes API server under the [clusterwide deny]({{< relref "/tutorials/connectivity/network-policies" >}}). It only adds allowed traffic, and takes effect within about a minute in namespaces that already have their own deny policy.

### policy.giantswarm.io/allow-metrics-scraping

Set to `"true"` on a namespace to allow ingress from the Giant Swarm metrics agent under the [clusterwide deny]({{< relref "/tutorials/connectivity/network-policies" >}}). It only adds allowed traffic, and takes effect within about a minute in namespaces that already have their own deny policy.

### policy.giantswarm.io/allow-webhook-ingress

Set to `"true"` on a namespace to allow ingress to admission and conversion webhooks under the [clusterwide deny]({{< relref "/tutorials/connectivity/network-policies" >}}). It only adds allowed traffic, and takes effect within about a minute in namespaces that already have their own deny policy.

### policy.giantswarm.io/default-deny

Set to `"false"` on a namespace to exclude it from the [clusterwide deny]({{< relref "/tutorials/connectivity/network-policies" >}}). Never set it on `kube-system` or `giantswarm`.

### policy.giantswarm.io/resource-kind

Description pending

<!-- TODO Found in PolicyException and PolicyExceptionDraft resources. Values are like `Deployment`, `CronJob`. -->

### policy.giantswarm.io/resource-name

Description pending

<!-- TODO Found in PolicyException and PolicyExceptionDraft resources. Values is the name of the resource the exception is for. -->

### policy.giantswarm.io/resource-namespace

Description pending

<!-- TODO Found in PolicyException and PolicyExceptionDraft resources. Values is the namespace of the resource the exception is for. -->

### ui.giantswarm.io/display

Affects whether or not a resource is intended for display in a user interface like the Giant Swarm web UI. For example, it can be used to hide irrelevant RBAC system roles from users. The value can either be `"true"` (to display a resource) or `"false"` (for hiding it). The default behavior depends on the context.

More information: [Source](https://github.com/giantswarm/k8smetadata/blob/v0.24.0/pkg/label/ui.go#L11)
