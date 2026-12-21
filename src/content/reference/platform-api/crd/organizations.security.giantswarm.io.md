---
title: Organization custom resource (CR) schema reference (group security.giantswarm.io)
diataxis_content_type: reference
linkTitle: Organization
description: |
  Schema reference for the Organization custom resource (CR), full name organizations.security.giantswarm.io.
  Organization represents schema for managed Kubernetes namespace.
  Reconciled by organization-operator.
weight: 100
crd:
  name_camelcase: Organization
  name_plural: organizations
  name_singular: organization
  group: security.giantswarm.io
  technical_name: organizations.security.giantswarm.io
  scope: Cluster
  source_repository: https://github.com/giantswarm/organization-operator
  source_repository_ref: v2.3.0
  versions:
    - v1alpha1
  topics:
    - managementcluster
layout: crd
user_questions:
  - What does an Organization map to in the cluster?
  - How does an Organization list its admins and capabilities?
owner:
  - https://github.com/orgs/giantswarm/teams/team-shield
aliases:
  - /use-the-api/management-api/crd/organizations.security.giantswarm.io/
technical_name: organizations.security.giantswarm.io
source_repository: https://github.com/giantswarm/organization-operator
source_repository_ref: v2.3.0
---

# Organization


<p class="crd-description">Organization represents schema for managed Kubernetes namespace.
Reconciled by organization-operator.</p>
<dl class="crd-meta">
<dt class="fullname">Full name:</dt>
<dd class="fullname">organizations.security.giantswarm.io</dd>
<dt class="groupname">Group:</dt>
<dd class="groupname">security.giantswarm.io</dd>
<dt class="singularname">Singular name:</dt>
<dd class="singularname">organization</dd>
<dt class="pluralname">Plural name:</dt>
<dd class="pluralname">organizations</dd>
<dt class="scope">Scope:</dt>
<dd class="scope">Cluster</dd>
<dt class="versions">Versions:</dt>
<dd class="versions"><a class="version" href="#v1alpha1" title="Show schema for version v1alpha1">v1alpha1</a></dd>
</dl>



<div class="crd-schema-version">
<h2 id="v1alpha1">Version v1alpha1</h2>


<h3 id="crd-example-v1alpha1">Example CR</h3>

```yaml
apiVersion: security.giantswarm.io/v1alpha1
kind: Organization
metadata:
  annotations:
    giantswarm.io/docs: https://docs.giantswarm.io/reference/cp-k8s-api/organizations.security.giantswarm.io/
  name: example-inc
spec: {}
```


<h3 id="property-details-v1alpha1">Properties</h3>


<div class="property depth-0">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.apiVersion">.apiVersion</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>APIVersion defines the versioned schema of this representation of an object.
Servers should convert recognized schemas to the latest internal value, and
may reject unrecognized values.
More info: <a href="https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources">https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources</a></p>

</div>

</div>
</div>

<div class="property depth-0">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.kind">.kind</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Kind is a string value representing the REST resource this object represents.
Servers may infer this from the endpoint the client submits requests to.
Cannot be updated.
In CamelCase.
More info: <a href="https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds">https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds</a></p>

</div>

</div>
</div>

<div class="property depth-0">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.metadata">.metadata</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

</div>
</div>

<div class="property depth-0">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec">.spec</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>OrganizationSpec defines the desired state of Organization</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.admins">.spec.admins</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">array</span>

</div>

<div class="property-description">
<p>Admins are the Users and Groups the organization is handed over to.
Each product derives its admin binding in the organization from this
list. No admins means the platform team manages the organization.
organization-operator does not read it.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.admins[*]">.spec.admins[*]</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>OrganizationAdmin is one admin of the organization: a User or a Group, by
the name the API server authenticates it with. A ServiceAccount is not an
admin, and neither is a name of the API server&rsquo;s own identities (system:).</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.admins[*].kind">.spec.admins[*].kind</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Kind is User or Group.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.admins[*].name">.spec.admins[*].name</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Name is the user&rsquo;s or the group&rsquo;s name.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.capabilities">.spec.capabilities</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Capabilities are the settings of the platform capabilities the
organization gets, one field for each capability.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.capabilities.agentPlatform">.spec.capabilities.agentPlatform</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>AgentPlatform is the organization&rsquo;s share of the installation&rsquo;s Agent
Platform. organization-operator does not read it.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.capabilities.agentPlatform.enabled">.spec.capabilities.agentPlatform.enabled</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">boolean</span>

</div>

<div class="property-description">
<p>Enabled gives the organization the Agent Platform and its namespace
there.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.capabilities.agentPlatform.harnesses">.spec.capabilities.agentPlatform.harnesses</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">array</span>

</div>

<div class="property-description">
<p>Harnesses are the names of the curated Harnesses the organization gets.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.capabilities.agentPlatform.harnesses[*]">.spec.capabilities.agentPlatform.harnesses[*]</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.capabilities.agentPlatform.workers">.spec.capabilities.agentPlatform.workers</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Workers sizes the organization&rsquo;s WorkerPool.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.capabilities.agentPlatform.workers.replicas">.spec.capabilities.agentPlatform.workers.replicas</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">integer</span>

</div>

<div class="property-description">
<p>Replicas is the number of warm workers of the organization&rsquo;s WorkerPool
while the organization uses them: while its namespace holds a
ModelConfig and an Agent (a curated copy counts), or a ModelConfig and
a session. The pool runs 0 while the namespace holds no ModelConfig,
while it holds no Agent and no session, and while the organization&rsquo;s
AgentPlatformOrphaned condition is True. A deleted organization runs
Replicas until its sessions are gone, so kagent can suspend its actors,
and 0 after.</p>

<p>Not set means 1; 0 set on purpose runs no worker.</p>

</div>

</div>
</div>

<div class="property depth-0">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status">.status</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>OrganizationStatus defines the observed state of Organization. More than
one controller writes it: organization-operator writes Namespace and its
kaas entry of Namespaces, the Agent Platform&rsquo;s operator writes its
agentPlatform entry of Namespaces, Capabilities.AgentPlatform and its
AgentPlatform conditions. Each writer writes its own fields and entries and
keeps the others. A JSON merge patch replaces a whole list, so a writer of
Namespaces or Conditions uses server-side apply with a field manager of its
own, or a patch with an optimistic lock.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.capabilities">.status.capabilities</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Capabilities are what the operator of each capability observed for the
organization, one field for each capability.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.capabilities.agentPlatform">.status.capabilities.agentPlatform</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>AgentPlatform is what the Agent Platform&rsquo;s operator observed for the
organization. organization-operator does not write it.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.capabilities.agentPlatform.lastAppliedRevision">.status.capabilities.agentPlatform.lastAppliedRevision</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>LastAppliedRevision is the last source revision the installation
Kustomization applied the organization from (e.g. <branch>@sha1:<sha>
for a GitRepository): that Kustomization&rsquo;s status.lastAppliedRevision
while the organization is in its settled inventory. It is kept while the
organization&rsquo;s AgentPlatformOrphaned condition is True, so a removed file
can be found in that revision. Empty when no such revision was recorded.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.capabilities.agentPlatform.publicNamespace">.status.capabilities.agentPlatform.publicNamespace</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>PublicNamespace is the name of the organization&rsquo;s public namespace, where
the organization shares agents and MCP servers with every person on the
installation. The Agent Platform&rsquo;s operator writes it in the same status
write as the AgentPlatformReady condition; organization-operator does not
write it. The organization&rsquo;s private namespace is the agentPlatform entry
of status.namespaces.</p>

<p>Read the public namespace from this field, then check that the namespace
carries the labels agent-platform.giantswarm.io/organization (the
organization&rsquo;s name), agent-platform.giantswarm.io/organization-uid (the
organization&rsquo;s UID) and agent-platform.giantswarm.io/space: public. An
empty field or a label that does not match means the public namespace is
not ready. Never derive the name from the organization&rsquo;s name.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.capabilities.agentPlatform.snapshotPrefix">.status.capabilities.agentPlatform.snapshotPrefix</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>SnapshotPrefix is where the organization&rsquo;s worker snapshots live,
s3://<bucket>/<uid>. The erasure deletes the prefix recorded here. Empty
when the operator has no snapshot bucket.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.conditions">.status.conditions</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">array</span>

</div>

<div class="property-description">
<p>Conditions are the conditions of every controller that reconciles the
organization, one for each type. The type of a capability&rsquo;s condition
starts with the capability&rsquo;s name in upper camel case, for example
AgentPlatformReady.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.conditions[*]">.status.conditions[*]</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Condition contains details for one aspect of the current state of this API Resource.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.conditions[*].lastTransitionTime">.status.conditions[*].lastTransitionTime</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>lastTransitionTime is the last time the condition transitioned from one status to another.
This should be when the underlying condition changed.  If that is not known, then using the time when the API field changed is acceptable.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.conditions[*].message">.status.conditions[*].message</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>message is a human readable message indicating details about the transition.
This may be an empty string.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.conditions[*].observedGeneration">.status.conditions[*].observedGeneration</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">integer</span>

</div>

<div class="property-description">
<p>observedGeneration represents the .metadata.generation that the condition was set based upon.
For instance, if .metadata.generation is currently 12, but the .status.conditions[x].observedGeneration is 9, the condition is out of date
with respect to the current state of the instance.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.conditions[*].reason">.status.conditions[*].reason</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>reason contains a programmatic identifier indicating the reason for the condition&rsquo;s last transition.
Producers of specific condition types may define expected values and meanings for this field,
and whether the values are considered a guaranteed API.
The value should be a CamelCase string.
This field may not be empty.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.conditions[*].status">.status.conditions[*].status</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>status of the condition, one of True, False, Unknown.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.conditions[*].type">.status.conditions[*].type</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>type of condition in CamelCase or in foo.example.com/CamelCase.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.namespace">.status.namespace</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Namespace is the namespace containing the resources for this organization.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.namespaces">.status.namespaces</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">array</span>

</div>

<div class="property-description">
<p>Namespaces are the organization&rsquo;s namespaces, one for each capability
that gives the organization a namespace. The operator of each
capability writes its own entry: the kaas entry is Namespace. Read a
capability&rsquo;s namespace from here; do not derive it from the name. The
agentPlatform entry is the organization&rsquo;s private namespace on the Agent
Platform. Its public namespace is not in this list: read it from
capabilities.agentPlatform.publicNamespace.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.namespaces[*]">.status.namespaces[*]</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>OrganizationNamespace is a namespace of the organization and the capability
it belongs to.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.namespaces[*].capability">.status.namespaces[*].capability</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Capability is the capability that the namespace belongs to, for example
kaas or agentPlatform.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.namespaces[*].name">.status.namespaces[*].name</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Name is the namespace&rsquo;s name.</p>

</div>

</div>
</div>





</div>



