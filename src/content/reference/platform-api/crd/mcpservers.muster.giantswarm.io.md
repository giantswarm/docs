---
title: MCPServer custom resource (CR) schema reference (group muster.giantswarm.io)
diataxis_content_type: reference
linkTitle: MCPServer
description: |
  Schema reference for the MCPServer custom resource (CR), full name mcpservers.muster.giantswarm.io.
  MCPServer is the Schema for the mcpservers API
weight: 100
crd:
  name_camelcase: MCPServer
  name_plural: mcpservers
  name_singular: mcpserver
  group: muster.giantswarm.io
  technical_name: mcpservers.muster.giantswarm.io
  scope: Namespaced
  source_repository: https://github.com/giantswarm/muster
  source_repository_ref: v5.79.0
  versions:
    - v1alpha1
  topics:
    - managementcluster
    - agent-platform
layout: crd
user_questions:
  - What does an MCPServer define?
  - How is an MCP server's command, environment and auth configured?
owner:
  - https://github.com/orgs/giantswarm/teams/team-bumblebee
aliases:
  - /use-the-api/management-api/crd/mcpservers.muster.giantswarm.io/
technical_name: mcpservers.muster.giantswarm.io
source_repository: https://github.com/giantswarm/muster
source_repository_ref: v5.79.0
---

# MCPServer


<p class="crd-description">MCPServer is the Schema for the mcpservers API</p>
<dl class="crd-meta">
<dt class="fullname">Full name:</dt>
<dd class="fullname">mcpservers.muster.giantswarm.io</dd>
<dt class="groupname">Group:</dt>
<dd class="groupname">muster.giantswarm.io</dd>
<dt class="singularname">Singular name:</dt>
<dd class="singularname">mcpserver</dd>
<dt class="pluralname">Plural name:</dt>
<dd class="pluralname">mcpservers</dd>
<dt class="scope">Scope:</dt>
<dd class="scope">Namespaced</dd>
<dt class="versions">Versions:</dt>
<dd class="versions"><a class="version" href="#v1alpha1" title="Show schema for version v1alpha1">v1alpha1</a></dd>
</dl>



<div class="crd-schema-version">
<h2 id="v1alpha1">Version v1alpha1</h2>


<h3 id="crd-example-v1alpha1">Example CR</h3>

```yaml
apiVersion: muster.giantswarm.io/v1alpha1
kind: MCPServer
metadata:
  name: git-tools
  namespace: default
spec:
  type: stdio
  autoStart: true
  command: npx
  args: ["@modelcontextprotocol/server-git"]
  env:
    GIT_ROOT: "/workspace"
    LOG_LEVEL: "info"
  description: "Git tools MCP server for repository operations"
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
<p>MCPServerSpec defines the desired state of MCPServer</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.approval">.spec.approval</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Approval sets, per tool of this server, whether a call runs (Allow),
asks a person first (Ask) or is hidden and refused (Block). It is set
by the server&rsquo;s connector admins: whoever may update MCPServers in its
namespace.</p>

<p>Unset, every tool is Allow and reported as not reviewed. There is
deliberately no default: a default would be applied to existing objects
on read and change what they allow.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.approval.rule">.spec.approval.rule</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Rule is what a tool without its own entry in Tools gets, a tool the
server adds later included: Allow, Ask or Block (hidden and refused
like a tool&rsquo;s own Block). Unset, such a tool is Allow.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.approval.tools">.spec.approval.tools</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Tools maps a tool&rsquo;s own name, as the server lists it (without
spec.toolPrefix, the family name or muster&rsquo;s x_ prefix), to Allow, Ask
or Block. An entry wins over Rule.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.args">.spec.args</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">array</span>

</div>

<div class="property-description">
<p>Args specifies the command line arguments for stdio type servers.
This field is only available when Type is &ldquo;stdio&rdquo;.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.args[*]">.spec.args[*]</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth">.spec.auth</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Auth configures authentication behavior for this MCP server.
This is only relevant for remote servers (streamable-http or sse).</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer">.spec.auth.authorizationServer</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>AuthorizationServer is an opt-out for backends that don&rsquo;t publish RFC 9728
Protected Resource Metadata. When set, muster&rsquo;s per-server OAuth login flow
(core_auth_login) skips PRM probing and uses these values directly. muster
logs each override use at INFO so non-compliance is observable.</p>

<p>This override does NOT bypass mcp-go&rsquo;s connect-time PRM probe; backends
without RFC 9728 metadata still reconcile to &ldquo;Auth Required&rdquo; on first
connect, then transition to &ldquo;Connected&rdquo; after <code>muster auth login</code>.</p>

<p>Setting AuthorizationServer does NOT change the RFC 8707 <code>resource</code>
parameter — that remains driven by the MCP server URL.</p>

<p>AuthorizationServer is mutually exclusive with ForwardToken: true and
TokenExchange.Enabled: true. The CRD admission rules above reject any
CR that combines them. Only valid when Type is &ldquo;oauth&rdquo;. A server that
needs the session&rsquo;s ID token next to the pinned grant sets
ForwardIdentity instead.</p>

<p>Use case: Atlassian Remote MCP and similar backends that publish RFC 8414
metadata at their resource origin instead of via RFC 9728.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.authorizationEndpoint">.spec.auth.authorizationServer.authorizationEndpoint</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>AuthorizationEndpoint is the authorization server&rsquo;s authorization
endpoint. Set it together with TokenEndpoint for an authorization server
that publishes no RFC 8414 / OIDC discovery document (GitHub:
<a href="https://github.com/login/oauth/authorize)">https://github.com/login/oauth/authorize)</a>. muster then performs no
discovery for this issuer and assumes S256 PKCE support, which the
operator asserts by pinning the endpoints.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.clientCredentialsSecretRef">.spec.auth.authorizationServer.clientCredentialsSecretRef</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>ClientCredentialsSecretRef references a Kubernetes Secret holding a
client registered with this authorization server out of band (a GitHub
App or OAuth App). When set, muster identifies itself with these
credentials instead of its Client ID Metadata Document or a dynamic
registration &ndash; the only option against an authorization server that
supports neither. The secret carries <code>client-id</code> and <code>client-secret</code>
(key names configurable in the reference).</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.clientCredentialsSecretRef.clientIdKey">.spec.auth.authorizationServer.clientCredentialsSecretRef.clientIdKey</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>ClientIDKey is the key in the secret data that contains the client ID.
Defaults to &ldquo;client-id&rdquo; if not specified.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.clientCredentialsSecretRef.clientSecretKey">.spec.auth.authorizationServer.clientCredentialsSecretRef.clientSecretKey</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>ClientSecretKey is the key in the secret data that contains the client secret.
Defaults to &ldquo;client-secret&rdquo; if not specified.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.clientCredentialsSecretRef.name">.spec.auth.authorizationServer.clientCredentialsSecretRef.name</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Name is the name of the Kubernetes Secret.
Required.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.clientCredentialsSecretRef.namespace">.spec.auth.authorizationServer.clientCredentialsSecretRef.namespace</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Namespace is the Kubernetes namespace where the secret is located.
If not specified, defaults to the MCPServer&rsquo;s namespace. An MCPServer
outside muster&rsquo;s own namespace may name only its own namespace here;
muster refuses the server otherwise.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.expectedIssuer">.spec.auth.authorizationServer.expectedIssuer</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>ExpectedIssuer is the issuer identifier the authorization server itself
publishes and puts in the RFC 9207 <code>iss</code> parameter of its authorization
responses, when that differs from Issuer. Issuer stays the identity the
grants are filed under; ExpectedIssuer only decides which value a
present <code>iss</code> on the callback has to equal. Set it when several
MCPServers pin one authorization server under different identities so
their grants stay apart &ndash; two GitHub Apps, say: each is pinned under
its own identity (<a href="https://github.com/apps/">https://github.com/apps/</a><slug>) with ExpectedIssuer
<a href="https://github.com/login/oauth">https://github.com/login/oauth</a>, the issuer GitHub sends. Needs
AuthorizationEndpoint and TokenEndpoint. Default: Issuer.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.grantScope">.spec.auth.authorizationServer.grantScope</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>GrantScope decides whom a token obtained from this authorization server
belongs to. <code>session</code> (the default) keeps today&rsquo;s behavior: the token is
bound to the login session that completed the browser flow, so every new
session signs in again. <code>subject</code> files the token under the user&rsquo;s
identity as well, so any later session of the same person &ndash; another
client, a re-login, a front-end whose bearer rotates &ndash; reuses the grant
without a new consent, until the person signs out of this server
(<code>core_auth_logout</code>) or everywhere. Use <code>subject</code> for external accounts
the person owns (GitHub), never for tokens that carry session-specific
authority. MCPServerAuth.GrantScope says the same for a server that
discovers its authorization server instead of pinning it.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.issuer">.spec.auth.authorizationServer.issuer</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Issuer is the OAuth 2.0 / OIDC issuer URL of the authorization server
the sign-in runs against, and the identity the session&rsquo;s grants are
filed under. It takes precedence over the authorization server the
endpoint&rsquo;s own RFC 9728 metadata names: the browser flow, the token
store, the connection and core_auth_logout all use this issuer, so an
endpoint that accepts tokens from an authorization server other than the
one it advertises is pinned by naming the accepting one here. It may be
muster&rsquo;s own identity provider; muster keeps the session&rsquo;s login token
apart from the grant. A change to this field takes effect on the next
core_auth_login, without a restart.
muster fetches AS metadata via the existing OAuth client, which performs
RFC 8414 / OIDC discovery against this issuer &ndash; unless
AuthorizationEndpoint and TokenEndpoint are set, in which case no
discovery happens and the issuer is only that identity. When the
authorization server publishes a different issuer identifier than the
identity pinned here, set ExpectedIssuer.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.revocationEndpoint">.spec.auth.authorizationServer.revocationEndpoint</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>RevocationEndpoint is the authorization server&rsquo;s RFC 7009 token
revocation endpoint. When the person disconnects a subject-scoped grant
(core_auth_logout), muster revokes its refresh and access tokens there
before dropping its copy, so the provider stops honouring them and the
next sign-in asks for consent again. Default: the revocation_endpoint
of the authorization server&rsquo;s metadata; set it for one whose metadata
names none or is pinned through AuthorizationEndpoint and TokenEndpoint
(GitLab: <a href="https://gitlab.example.com/oauth/revoke">https://gitlab.example.com/oauth/revoke</a>). Without either, the
grant stays valid at the provider until it expires.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.scopes">.spec.auth.authorizationServer.scopes</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Scopes is the OAuth scope parameter value (RFC 6749 §3.3 wire format:
space-separated scope tokens). Matches existing TokenExchangeConfig.Scopes.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.authorizationServer.tokenEndpoint">.spec.auth.authorizationServer.tokenEndpoint</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>TokenEndpoint is the authorization server&rsquo;s token endpoint (GitHub:
<a href="https://github.com/login/oauth/access_token)">https://github.com/login/oauth/access_token)</a>. See AuthorizationEndpoint.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.forwardIdentity">.spec.auth.forwardIdentity</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">boolean</span>

</div>

<div class="property-description">
<p>ForwardIdentity sends the session&rsquo;s upstream ID token &ndash; the token
ForwardToken would put in Authorization &ndash; in the X-Muster-Id-Token
header on every request to this server, next to the grant of its pinned
authorization server, which Authorization keeps carrying unchanged. It
is for a server that acts for the person on two systems: one through the
pinned grant (a GitHub App user token, say) and one through calls back
with the person&rsquo;s own identity (their Kubernetes access). The token is
read on every request, so a refreshed one is sent once the session holds
it; a session without an upstream ID token sends no header, and a server
without this field never receives it.</p>

<p>Only valid with Type &ldquo;oauth&rdquo; and AuthorizationServer set. RequiredAudiences
of such a server are requested at login as for a ForwardToken server, so
the forwarded ID token carries them.</p>

<p>The forwarded ID token is not audience-scoped to this server, as with
ForwardToken: the same token is accepted by every backend that trusts
its issuer and audiences, so a ForwardIdentity server must be trusted as
much as a ForwardToken backend.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.forwardToken">.spec.auth.forwardToken</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">boolean</span>

</div>

<div class="property-description">
<p>ForwardToken enables ID token forwarding for SSO.
When true, muster forwards the session&rsquo;s upstream dex ID token (or, for
sessions established by a trusted-issuer bearer, that IdP-issued bearer)
to this server byte-identical, instead of triggering a separate OAuth
flow. Every forwarded token is issued by the IdP (dex); muster is not
an identity provider, never signs tokens, and no backend is ever
configured to trust a muster JWKS. The downstream server must trust the
IdP&rsquo;s issuer/JWKS (e.g. muster&rsquo;s client ID in its TrustedAudiences for
forwarded dex ID tokens).</p>

<p>The forwarded token is not audience-scoped to this server: the same
token is accepted by every forwardToken backend, so all forwardToken
backends must be equally trusted. A token&rsquo;s nested act claim (minted
by the IdP, e.g. via exchange at dex) carries the delegation chain for
backend authorization decisions.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.grantScope">.spec.auth.grantScope</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>GrantScope decides whom the grant of this server&rsquo;s OAuth sign-in
belongs to, whichever authorization server the server uses: the one
muster discovers through the server&rsquo;s RFC 9728 Protected Resource
Metadata, or the one pinned in AuthorizationServer. <code>session</code> (the
default) binds the grant to the login session that completed the
browser flow. <code>subject</code> files it under the person as well, so every
later session of the same person &ndash; another client, an agent
conversation, a session after a muster restart &ndash; connects with it
without a new consent, until the person signs out of the server
(<code>core_auth_logout</code>). The semantics are those of
AuthorizationServer.GrantScope, which a pinned server may set instead;
set both only to the same value.</p>

<p>muster decides grant scope per authorization server: a server with
<code>subject</code> and no pin makes the issuer it discovers subject-scoped, as a
pin with <code>grantScope: subject</code> does for its issuer, and the
one-description-per-issuer rule of the pins applies to it, except that
an issuer an operator names in an AuthorizationServer pin keeps that
pin&rsquo;s description. <code>subject</code> is only valid with Type &ldquo;oauth&rdquo; and
neither ForwardToken nor TokenExchange, which obtain no grant of their
own; <code>session</code> is accepted everywhere.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.principalAudience">.spec.auth.principalAudience</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>PrincipalAudience is this server&rsquo;s client ID at muster&rsquo;s Dex. Set, the
server serves the organization principal of its namespace
(muster&rsquo;s aggregator.oauth.server.organizationPrincipals) and no one
else: muster reaches it only for calls made as that principal, on the
principal&rsquo;s own connection, and refuses every other caller, a person
included, without connecting.</p>

<p>On every request muster sends <code>Authorization: Bearer &lt;ID token&gt;</code>, the
principal&rsquo;s token from muster&rsquo;s Dex for this audience (client
credentials with the scope audience:server:client_id:<principalAudience>),
renewed before it expires. Its iss is muster&rsquo;s Dex, its aud
[<principalAudience>, <principal's client ID>], its azp the principal&rsquo;s
client ID and its sub Dex&rsquo;s encoding of that client; it names no
organization, so the server maps azp to the organization in its own
configuration. Dex issues it only when this client lists the
principal&rsquo;s client in its trustedPeers.</p>

<p>muster sends it only to a URL the platform lists for this audience in
its own configuration (aggregator.oauth.server.principalAudiences);
any other server is Failed (reason PrincipalAudienceNotAllowed) and
muster obtains no token for it.</p>

<p>Allowed in an organization&rsquo;s namespace. Only with type
&ldquo;streamable-http&rdquo; and auth type &ldquo;none&rdquo;, and with none of the person&rsquo;s
identity: forwardToken, forwardIdentity, tokenExchange,
authorizationServer, providerApps, requiredAudiences.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.providerApps">.spec.auth.providerApps</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">array</span>

</div>

<div class="property-description">
<p>ProviderApps names the provider Apps (muster&rsquo;s aggregator.providerApps)
whose grants this server receives. On every request muster attaches the
access token of each named App the person granted, in the header
X-Muster-Grant-<app>, refreshed ahead of its expiry; an App the person
did not grant sends no header. A tool result that names missing Apps
({&ldquo;status&rdquo;: &ldquo;grant_required&rdquo;, &ldquo;apps&rdquo;: [&hellip;]} in structuredContent) is
answered auth_required with each App&rsquo;s sign-in link. The person&rsquo;s
connection is made as the person, so this needs ForwardToken or
ForwardIdentity.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.providerApps[*]">.spec.auth.providerApps[*]</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.requiredAudiences">.spec.auth.requiredAudiences</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">array</span>

</div>

<div class="property-description">
<p>RequiredAudiences specifies additional audience(s) that the forwarded ID token
should contain. When ForwardToken is true, muster will request these audiences
from the upstream IdP (e.g., Dex) using cross-client scopes.</p>

<p>This is used when the downstream server requires tokens with specific audiences,
for example when forwarding tokens to Kubernetes for OIDC authentication:
  requiredAudiences:
    - &ldquo;dex-k8s-authenticator&rdquo;</p>

<p>At user authentication, muster collects all requiredAudiences from MCPServers
with forwardToken: true or forwardIdentity: true and requests them all
from the IdP.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.requiredAudiences[*]">.spec.auth.requiredAudiences[*]</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.sigv4">.spec.auth.sigv4</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>SigV4 configures AWS Signature Version 4 request signing. Required when
Type is &ldquo;sigv4&rdquo;, and rejected otherwise.</p>

<p>Unlike the OAuth mechanisms above, this is a machine identity: every
request signs as muster itself, not as the calling user, so it never
touches the session-scoped client machinery. Only valid together with
spec.type &ldquo;streamable-http&rdquo;.</p>

<p>ForwardToken and TokenExchange are rejected alongside it by the rule
above. AuthorizationServer needs no rule of its own: it already requires
Type &ldquo;oauth&rdquo;, which the sigv4 pairing rule excludes.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.sigv4.region">.spec.auth.sigv4.region</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Region is the SigV4 signing region. It must match the region in URL,
because the signature&rsquo;s credential scope is checked against the
endpoint. This is not the region the backend operates in — that is
MCPServerSpec.Meta.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.sigv4.roleArn">.spec.auth.sigv4.roleArn</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>RoleARN, when set, is assumed from the pod&rsquo;s base credentials before
signing. Leave empty to sign as the pod&rsquo;s own identity.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.sigv4.service">.spec.auth.sigv4.service</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Service is the SigV4 signing service name. It defaults to the first
hostname label of URL, which is how AWS&rsquo;s own clients derive it:
aws-mcp.eu-central-1.api.aws signs as service &ldquo;aws-mcp&rdquo;.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange">.spec.auth.tokenExchange</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>TokenExchange enables SSO via RFC 8693 Token Exchange for cross-cluster SSO.
When configured, muster exchanges its local token for a token valid on the
remote cluster&rsquo;s Identity Provider (e.g., Dex).</p>

<p>Use TokenExchange when:
  - The remote cluster has its own Dex instance
  - The remote Dex is configured with an OIDC connector for muster&rsquo;s Dex
  - You need a token issued by the remote cluster&rsquo;s IdP (not just forwarded)</p>

<p>Token exchange takes precedence over ForwardToken if both are configured.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.clientCredentialsSecretRef">.spec.auth.tokenExchange.clientCredentialsSecretRef</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>ClientCredentialsSecretRef references a Kubernetes Secret containing
client credentials for authenticating with the remote Dex&rsquo;s token endpoint.
This is required when the remote Dex requires client authentication for
token exchange (RFC 8693).</p>

<p>The secret should contain:
  - client-id: The OAuth client ID registered on the remote Dex
  - client-secret: The OAuth client secret for authentication</p>

<p>Example secret:</p>

<pre><code>apiVersion: v1
kind: Secret
metadata:
  name: grizzly-token-exchange-credentials
  namespace: muster
type: Opaque
stringData:
  client-id: muster-token-exchange
  client-secret: &lt;secret-value&gt;
</code></pre>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.clientCredentialsSecretRef.clientIdKey">.spec.auth.tokenExchange.clientCredentialsSecretRef.clientIdKey</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>ClientIDKey is the key in the secret data that contains the client ID.
Defaults to &ldquo;client-id&rdquo; if not specified.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.clientCredentialsSecretRef.clientSecretKey">.spec.auth.tokenExchange.clientCredentialsSecretRef.clientSecretKey</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>ClientSecretKey is the key in the secret data that contains the client secret.
Defaults to &ldquo;client-secret&rdquo; if not specified.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.clientCredentialsSecretRef.name">.spec.auth.tokenExchange.clientCredentialsSecretRef.name</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Name is the name of the Kubernetes Secret.
Required.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.clientCredentialsSecretRef.namespace">.spec.auth.tokenExchange.clientCredentialsSecretRef.namespace</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Namespace is the Kubernetes namespace where the secret is located.
If not specified, defaults to the MCPServer&rsquo;s namespace. An MCPServer
outside muster&rsquo;s own namespace may name only its own namespace here;
muster refuses the server otherwise.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.connectorId">.spec.auth.tokenExchange.connectorId</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>ConnectorID is the ID of the OIDC connector on the remote Dex that
trusts the local cluster&rsquo;s Dex, sent as Dex&rsquo;s connector_id parameter.
Required for a person&rsquo;s exchange. A delegated caller&rsquo;s exchange sends
none: it goes to the Dex that issued the delegated token, which verifies
it with its own keys, so a server only delegated callers reach may leave
it empty. With IDJAG it is optional: unset, no connector_id is sent and
Dex reads the connector from the subject token; set, Dex serves only
people signed in through that connector.
Example: &ldquo;cluster-a-dex&rdquo;</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.dexTokenEndpoint">.spec.auth.tokenExchange.dexTokenEndpoint</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>DexTokenEndpoint is the URL used to connect to the remote cluster&rsquo;s Dex token endpoint.
This may differ from the issuer URL when access goes through a proxy.
Required when Enabled is true and IDJAG is unset.
Example: <a href="https://dex.cluster-b.example.com/token">https://dex.cluster-b.example.com/token</a> (direct)
Example: <a href="https://dex-cluster.proxy.example.com/token">https://dex-cluster.proxy.example.com/token</a> (via proxy)</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.enabled">.spec.auth.tokenExchange.enabled</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">boolean</span>

</div>

<div class="property-description">
<p>Enabled determines whether token exchange should be attempted.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.expectedIssuer">.spec.auth.tokenExchange.expectedIssuer</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>ExpectedIssuer is the expected issuer URL in the exchanged token&rsquo;s &ldquo;iss&rdquo; claim.
This should match the remote Dex&rsquo;s configured issuer URL.
When access goes through a proxy, this differs from DexTokenEndpoint.
If not specified, the issuer is derived from DexTokenEndpoint (backward compatible).
Example: <a href="https://dex.cluster-b.example.com">https://dex.cluster-b.example.com</a></p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.idJAG">.spec.auth.tokenExchange.idJAG</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>IDJAG obtains the backend&rsquo;s own access token with an identity assertion grant.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.idJAG.clientId">.spec.auth.tokenExchange.idJAG.clientId</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>ClientID is muster&rsquo;s private_key_jwt client at the backend. It defaults to
the URL of muster&rsquo;s ID-JAG Client ID Metadata Document; set it only for a
backend that registered muster under another client ID.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.idJAG.issuer">.spec.auth.tokenExchange.idJAG.issuer</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Issuer is the exact backend issuer, including any trailing slash. When
unset, it is the only authorization server listed in the backend&rsquo;s
RFC 9728 protected resource metadata, which must be on the backend&rsquo;s
origin. When set, it pins the issuer: the metadata must list it.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.idJAG.resource">.spec.auth.tokenExchange.idJAG.resource</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Resource is the RFC 8707 identifier served by this backend. When unset,
it is the resource named in the backend&rsquo;s RFC 9728 protected resource
metadata. When set, it pins the resource: the metadata must name it.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.tokenExchange.scopes">.spec.auth.tokenExchange.scopes</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Scopes are permissions at the target authorization server. With IDJAG,
these are backend permissions; empty leaves the IdP&rsquo;s default policy.
Legacy ID-token exchanges default to &ldquo;openid profile email groups&rdquo; at runtime.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.auth.type">.spec.auth.type</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Type specifies the authentication type.
Supported values:
  - &ldquo;oauth&rdquo;: OAuth 2.0/OIDC authentication
  - &ldquo;none&rdquo;: No authentication
  - &ldquo;sigv4&rdquo;: AWS Signature Version 4, signed with muster&rsquo;s own machine
    identity. See SigV4.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.autoStart">.spec.autoStart</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">boolean</span>

</div>

<div class="property-description">
<p>AutoStart determines whether this MCP server should be automatically started
when the muster system initializes or when dependencies become available.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.command">.spec.command</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Command specifies the executable path for stdio type servers.
This field is required when Type is &ldquo;stdio&rdquo;.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.description">.spec.description</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Description provides a human-readable description of this MCP server&rsquo;s purpose.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.env">.spec.env</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Env contains environment variables to set for a stdio server&rsquo;s process
when it is started. Only allowed when Type is &ldquo;stdio&rdquo;: a remote server
has no process to receive them. A remote server that needs a credential
reads it from a Secret through HeadersFrom.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.family">.spec.family</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Family declares that this MCP server is an instance of a family of
equivalent servers (for example, multiple kubernetes MCP servers pointed
at different clusters). When set, the aggregator exposes tools from all
servers in the same family under a single name
({musterPrefix}<em>{family.name}</em>{toolName}) with a required parameter
(named by family.instanceArg) that selects which instance handles the
call. The parameter is always required even for single-instance families
so skills written against the family name remain stable as instances are
added or removed. When unset, the legacy per-server prefixing applies
({musterPrefix}<em>{toolPrefix-or-name}</em>{toolName}).</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.family.instanceArg">.spec.family.instanceArg</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>InstanceArg names the required parameter callers use to select which
family member handles the tool call (for example &ldquo;management_cluster&rdquo;,
&ldquo;country&rdquo;, &ldquo;model&rdquo;). All servers declaring the same family.name must
agree on InstanceArg; if they diverge, the aggregator falls back to
per-server prefixing for the entire family and logs a warning.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.family.name">.spec.family.name</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Name is the family identifier. Servers sharing the same Name expose
their tools as {musterPrefix}<em>{Name}</em>{toolName}.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.headers">.spec.headers</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Headers contains HTTP headers to send with requests to remote MCP servers.
This field is only relevant when Type is &ldquo;streamable-http&rdquo; or &ldquo;sse&rdquo;.</p>

<p>Everyone who can read the MCPServer can read these values, so they hold
no credential: a value in an Authorization, Proxy-Authorization, Cookie
or X-API-Key header (in any case) is refused. Send a credential with
HeadersFrom instead.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.headersFrom">.spec.headersFrom</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">array</span>

</div>

<div class="property-description">
<p>HeadersFrom lists HTTP headers whose values muster reads from a Secret
in the MCPServer&rsquo;s own namespace, each time it connects to the server.
It is the place for a credential such as an Authorization header: the
value never enters the MCPServer, muster&rsquo;s service data or the output
of a core tool. An entry wins over a Headers entry of the same name.
Only relevant when Type is &ldquo;streamable-http&rdquo; or &ldquo;sse&rdquo;.</p>

<p>A connection that carries a person&rsquo;s own credential (an OAuth sign-in,
a forwarded or exchanged token) sends its own Authorization header, so
an Authorization entry here reaches only muster&rsquo;s own connection.</p>

<p>Header names are case-insensitive, so two entries whose names differ
only in case are refused.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.headersFrom[*]">.spec.headersFrom[*]</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>MCPServerHeaderFrom is an HTTP header whose value muster reads from a
Secret, in the shape of kagent&rsquo;s RemoteMCPServer headersFrom.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.headersFrom[*].name">.spec.headersFrom[*].name</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Name is the HTTP header name, for example Authorization.</p>

</div>

</div>
</div>

<div class="property depth-3">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.headersFrom[*].valueFrom">.spec.headersFrom[*].valueFrom</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>ValueFrom names the Secret key that holds the header&rsquo;s value.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.headersFrom[*].valueFrom.key">.spec.headersFrom[*].valueFrom.key</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Key is the key in the Secret&rsquo;s data that holds the value.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.headersFrom[*].valueFrom.name">.spec.headersFrom[*].valueFrom.name</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Name is the name of the Secret.</p>

</div>

</div>
</div>

<div class="property depth-4">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.headersFrom[*].valueFrom.type">.spec.headersFrom[*].valueFrom.type</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Type is the kind of object that holds the value. Only Secret.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.meta">.spec.meta</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Meta is the former name of RequestMeta and is read the same way.
Setting both is refused.</p>

<p>Deprecated: use RequestMeta.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.progress">.spec.progress</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>Progress configures how progress the server reports on a tool call
affects that call&rsquo;s budget. Unset, progress keeps a tool call going for
up to 3600 seconds.</p>

</div>

</div>
</div>

<div class="property depth-2">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.progress.maxDuration">.spec.progress.maxDuration</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">integer</span>

</div>

<div class="property-description">
<p>MaxDuration bounds, in seconds, a tool call kept going by progress. On
a tool call, each progress notification from the server restarts
Timeout, up to MaxDuration; muster sends the server a progressToken on
every tool call, whether its caller asked for progress or not. Any other
operation stays bounded by Timeout. A value equal to Timeout extends
nothing. Unset, 3600.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.requestMeta">.spec.requestMeta</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">object</span>

</div>

<div class="property-description">
<p>RequestMeta contains entries added to the <code>params._meta</code> object of every
outbound JSON-RPC request that carries <code>params</code>. It carries server-wide
configuration to a backend that reads it from the MCP metadata field
instead of from tool arguments.</p>

<p>Keys follow the MCP <code>_meta</code> key format. Keys reserved by MCP, and the
ones muster and OpenTelemetry set themselves, are refused. muster does
not forward a caller&rsquo;s <code>_meta</code>, so an entry here applies to every call
unless muster has already set the same key on that request. Requests
without <code>params</code> are left untouched.</p>

<p>Everyone who can read the MCPServer can read these values, so they hold
no credential.</p>

<p>The entries are added by an HTTP round tripper shared by every remote
client, so they apply to <code>streamable-http</code> and <code>sse</code> alike, with or
without auth. For a SigV4 server the round tripper runs before the
signer, because the signature covers a hash of the body.</p>

<p>The AWS-hosted MCP server reads the region it operates in from
<code>AWS_REGION</code> and falls back to us-east-1 without it, so a SigV4 server
must set that key. It is a different value from Auth.SigV4.Region, the
signing region, which must match the endpoint.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.restartRequestedAt">.spec.restartRequestedAt</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>RestartRequestedAt requests a one-shot restart of this server&rsquo;s service.
Restart is an action, not a steady state, so it cannot be a boolean: the
caller writes a timestamp, which doubles as the audit record of when the
restart was requested. The reconciler restarts the service only when this
differs from status.lastRestartedAt, then mirrors the processed value
into status — repeated reconciles of an already-processed request are
no-ops (issue #1055).</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.suspended">.spec.suspended</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">boolean</span>

</div>

<div class="property-description">
<p>Suspended declares the desired lifecycle state of this server&rsquo;s service.
When true, the reconciler stops the service (and refuses to start it)
until the field is set back to false. This is the CR-driven replacement
for the imperative start/stop tools: writing it is authorized and
audited by the apiserver like any other spec mutation (issue #1055).</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.timeout">.spec.timeout</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">integer</span>

</div>

<div class="property-description">
<p>Timeout bounds every operation on the server in seconds, a tool call
included, for every type; for a remote server also the connect and the
health probe. See Progress for a tool call that reports progress.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.toolPrefix">.spec.toolPrefix</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>ToolPrefix is an optional prefix that will be prepended to all tool names
provided by this MCP server. This helps avoid naming conflicts when multiple
servers provide tools with similar names.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.type">.spec.type</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>
<span class="property-required">Required</span>
</div>

<div class="property-description">
<p>Type specifies how this MCP server should be executed.
Supported values: &ldquo;stdio&rdquo; for local processes, &ldquo;streamable-http&rdquo; for HTTP-based servers, &ldquo;sse&rdquo; for Server-Sent Events.</p>

<p>&ldquo;stdio&rdquo; is CLI-only. A stdio server is started as a subprocess of the muster
process, so a muster running in Kubernetes mode rejects it: the tool handlers
fail the call, and a CR applied directly through the API server is reconciled
to state Failed instead of spawning a process in the muster pod. Run the MCP
server as its own workload and use &ldquo;streamable-http&rdquo; or &ldquo;sse&rdquo; instead.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.spec.url">.spec.url</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>URL is the endpoint where the remote MCP server can be reached
This field is required when Type is &ldquo;streamable-http&rdquo; or &ldquo;sse&rdquo;.
Examples: <a href="http://mcp-server:8080/mcp">http://mcp-server:8080/mcp</a>, <a href="https://api.example.com/mcp">https://api.example.com/mcp</a></p>

<p>The URL holds no credential: a user name or password in it is refused.
Put the credential in a Secret and send it with HeadersFrom. The rule is
a regex, because CEL&rsquo;s URL library has no accessor for the user info.</p>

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
<p>MCPServerStatus defines the observed state of MCPServer.</p>

<p>This status reflects server-side observable state including auth requirements.
It captures infrastructure connectivity as well as whether the server demands
authentication (e.g. &ldquo;Auth Required&rdquo;). Per-user session state (which specific
user is authenticated, token expiry, etc.) is tracked separately in the
Session Registry (internal/aggregator/session_registry.go).</p>

<p>Server-Side State (CRD):
  - State: Running/Connected/Starting/Connecting/Stopped/Disconnected/Auth Required/Awaiting Session/Failed
  - Conditions: Standard K8s conditions for detailed status</p>

<p>Per-User Session State (Session Registry):
  - ConnectionStatus: Connected, PendingAuth, Failed (per-user)
  - AuthStatus: Authenticated, AuthRequired, TokenExpired (per-user)
  - AvailableTools: Tools visible to this specific user</p>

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
<p>Conditions represent the latest available observations of the MCPServer&rsquo;s current state.
Standard condition types:
  - Ready: True while the server is reachable (Running, Connected, Auth
    Required, Awaiting Session), False otherwise. The reason is the state
    in one word (Connected, AwaitingSession, AuthRequired, Connecting,
    Disconnected, Suspended, Failed) or, for a server Failed by its token
    exchange, the class of the failure (TokenExchangeCredentials,
    TokenExchangeEndpoint, TokenExchangeConnector). The message explains
    the state: for Awaiting Session the per-session mechanism, the token
    endpoint and connector, and when the last exchange succeeded; for
    Failed the error.</p>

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
<h3 class="property-path" id="v1alpha1-.status.consecutiveFailures">.status.consecutiveFailures</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">integer</span>

</div>

<div class="property-description">
<p>ConsecutiveFailures tracks the number of consecutive connection failures.
This is used for exponential backoff and to identify unreachable servers.
Reset to 0 when a connection succeeds.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.icon">.status.icon</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>Icon is the icon the server declares in its initialize result,
otherwise a built-in brand icon when spec.url is on a known brand
domain, or is in-cluster and names a known brand as service,
namespace or first path segment. It is a data: URI (data:<mime>;base64,&hellip;) of type
image/svg+xml, image/png, image/jpeg or image/webp; the whole data: URI
is at most 65536 characters. SVG icons are sanitised (allowlist) before
they are stored. Absent when there is neither.
Render only as an image (e.g. <img src>); never inline the markup.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.lastAttempt">.status.lastAttempt</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>LastAttempt indicates when the last connection attempt was made.
Used with ConsecutiveFailures to implement exponential backoff.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.lastConnected">.status.lastConnected</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>LastConnected indicates when the server was last successfully connected</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.lastError">.status.lastError</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>LastError contains any error message from the most recent server operation.
Note: Per-user authentication errors are tracked in the Session Registry,
not here. This field only contains infrastructure-level errors.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.lastFailureHTTPStatus">.status.lastFailureHTTPStatus</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">integer</span>

</div>

<div class="property-description">
<p>LastFailureHTTPStatus is the HTTP status code the endpoint answered the
most recent failed connection attempt with, for example 504 from a
gateway in front of the server or 404 from a backend whose route is
not served yet. Absent when the attempt got no HTTP response at all
(connection refused, DNS failure, timeout) or the last attempt
succeeded. Together with LastError it tells an upstream outage from an
endpoint nothing listens on.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.lastRestartedAt">.status.lastRestartedAt</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>LastRestartedAt mirrors the spec.restartRequestedAt value most recently
processed by the reconciler. A restart is performed only when the two
differ (spec-is-desired / status-is-observed idiom, issue #1055).</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.nextRetryAfter">.status.nextRetryAfter</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>NextRetryAfter indicates the earliest time when the next retry should be attempted.
The wait doubles with every consecutive failure, starting at 30 seconds,
and is capped (2 minutes by default) so a recovered upstream is noticed
within the cap plus the retry tick, however long the outage lasted.
Absent while no retry is scheduled.</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.restartCount">.status.restartCount</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">integer</span>

</div>

<div class="property-description">
<p>RestartCount tracks how many times this server has been restarted (stdio only)</p>

</div>

</div>
</div>

<div class="property depth-1">
<div class="property-header">
<h3 class="property-path" id="v1alpha1-.status.state">.status.state</h3>
</div>
<div class="property-body">
<div class="property-meta">
<span class="property-type">string</span>

</div>

<div class="property-description">
<p>State represents the high-level infrastructure state of the MCP server.
This is independent of user session state (authentication, connection status).</p>

<p>For stdio servers: Running, Starting, Stopped, Failed
For remote servers: Connected, Auth Required, Awaiting Session, Connecting, Disconnected, Failed</p>

</div>

</div>
</div>





</div>



