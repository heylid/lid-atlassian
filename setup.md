# Setting up Atlassian (Jira and Confluence) for Lid

The Atlassian integration gives the agent Atlassian's remote MCP server (the Rovo MCP server,
`https://mcp.atlassian.com/v2/mcp`): Jira and Confluence on the sites you grant. Lid applies the
credential to requests to `mcp.atlassian.com` only; the sandbox never holds it. The agent acts as
whoever the credential belongs to, and its writes are visible to other people.

## What Lid asks for

| Where | Name | What to choose |
|---|---|---|
| Credential slot | Atlassian account | Either an Atlassian OAuth sign-in, or a **service account API key** |

There are no other settings.

## Choose OAuth or a service account key

| Choose | When |
|---|---|
| **OAuth** (recommended) | You can sign in to Atlassian in your browser. Nothing for an admin to turn on beforehand (an admin may restrict redirect URLs, see Failures). You pick the sites at sign-in. |
| **Service account API key** | You want the agent to act as its own account, not as you, with only the scopes you pick. An organization admin must create it and turn on API token authentication first. |

**Not supported:** a personal API token (the one tied to your email, sent as Basic auth). Lid sends
a key as `Authorization: Bearer`, which only a service account key accepts. Use OAuth or a
service account.

## OAuth

1. In Lid's credential form for Atlassian, choose to sign in with Atlassian.
2. Sign in and complete the consent screen. Choose which **sites** to grant: you may pick several
   Jira and Confluence sites, as long as they belong to the same organization. To change the
   selection later, disconnect and sign in again.
3. If you can pick only one site, an organization admin has turned off access to multiple sites
   (see Failures).

## Service account API key

An organization admin does the first two steps in Atlassian Administration
(<https://admin.atlassian.com>).

1. **Turn on API token authentication.** Select the organization, then **Connectors**, **Atlassian
   MCP server**, and in the **Authentication** section turn **API token** on.
2. **Create the service account.** **Directory**, **Service accounts**, **Create a service
   account**. Give it a name and add the **app roles** it needs, on the sites it will use (for
   example a Jira and a Confluence user role). It can reach only the sites and apps it has a role
   on.
3. **Create the key.** Open the service account, **Create credentials**, choose **API token**,
   **Next**. Name it and set an expiration (1 to 365 days; the default is one year), **Next**.
4. **Choose scopes.** Include **`read:me`** and **`read:account`**: without them the server
   cannot identify the service account. Add the Jira and Confluence scopes the agent needs, for
   example `read:jira-work` to read issues and `write:jira-work` to change them. Scopes cannot be
   changed later: to change them, create a new key.
5. **Create** and copy the key (it is shown once) into Lid's credential form (never into the
   chat). When it expires, create a new key and replace the credential.

## Failures

| What you see | Cause and fix |
|---|---|
| The server answers that the token is missing or invalid, with a key | The key is not a service account key (a personal token won't work), it expired, or it was mistyped. Create a service account key and replace the credential. |
| The key is refused or does nothing, and the organization is new to MCP | **API token** is off. An admin turns it on: **Connectors**, **Atlassian MCP server**, **Authentication**. |
| The server can't identify the account, or a call fails for a missing scope | The key lacks `read:me` or `read:account`, or the Jira or Confluence scope for that call. Scopes can't be edited: create a new key with them. |
| An error that the app is not installed on the instance, or the account sees no sites | The service account has no app role on that site or product. Add one under **Directory**, **Service accounts**. |
| `Access denied: Your organization admin has not authorized the write permission.` (or `read`, `search`) | An admin has not allowed that permission for the MCP server: **Connectors**, **Atlassian MCP server**, **Permissions** tab. |
| Consent screen: `Your organization admin must authorize access from this redirect URL.` | An admin must allow the redirect URL named in the error: **Connectors**, **Atlassian MCP server**, the domain settings (**Add domain**; **Allow Atlassian supported domains** controls Atlassian's own). Then sign in again, in a private window. |
| Only one site can be selected at sign-in | An admin turned off **Enable access to multiple sites and workspaces** (**Access** tab). Ask them to turn it on, then disconnect and sign in again; it affects only new connections. |
| A 403 that mentions an IP address | It may be the organization's IP allowlist (managed in Atlassian Administration) blocking the request. This guide doesn't know an address to add. |
| Some tools you expect are missing | The server lists some tools only through its `discover` tool, and some tools aren't available to API keys. The agent can ask the server to discover them. |
| Lid says the credential needs connecting again | The OAuth sign-in expired or was revoked, or the key expired: sign in again, or replace the key. |

Sources: [Getting started with the Atlassian Remote MCP server](https://support.atlassian.com/atlassian-rovo-mcp-server/docs/getting-started-with-the-atlassian-remote-mcp-server/),
[Configuring authentication via API token](https://support.atlassian.com/atlassian-rovo-mcp-server/docs/configuring-authentication-via-api-token/),
[Control Atlassian Rovo MCP server settings](https://support.atlassian.com/security-and-access-policies/docs/control-atlassian-rovo-mcp-server-settings/),
[Configure Atlassian MCP server permissions](https://support.atlassian.com/security-and-access-policies/docs/configure-atlassian-mcp-server-permissions/),
[Manage API tokens for service accounts](https://support.atlassian.com/user-management/docs/manage-api-tokens-for-service-accounts/).
Menu names and error wording are Atlassian's and may differ; rows without a quotation describe a symptom.
