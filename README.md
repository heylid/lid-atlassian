# lid-atlassian

The Atlassian extension for [Lid](https://heylid.com). It is built into Lid: Lid pins a commit
of this repository and ships it.

## What it does

Add the **Atlassian** integration to a profile and the agent gets Atlassian's remote MCP server
(`https://mcp.atlassian.com/v2/mcp`, the Rovo MCP server): Jira and Confluence through one
server, on the Atlassian sites you granted. The agent is told to read before it writes and to
leave deletes and permission changes to an explicit request.

Lid applies the credential to requests to `mcp.atlassian.com` itself; the sandbox never holds
it (the `mcp` entry's `credential` field, [epic 109](https://github.com/heylid/lid-system-docs/issues/109)).

## Connecting

The integration has one credential slot, `atlassian`. It takes either:

- **OAuth** (`mcp-oauth`, the default way): sign in with Atlassian from Lid's web app and
  choose the sites to grant. Lid keeps the tokens and refreshes them.
- **A service account API key** (`static-secret`, sent as `Authorization: Bearer <key>` to
  `mcp.atlassian.com`). An Atlassian admin creates the service account and the key. Include
  `read:me` and `read:account` in the key's scopes, alongside the Jira and Confluence scopes
  the agent should have.

**Personal API tokens are not supported.** Atlassian wants them as Basic auth
(`email:token`), which Lid's credential placement does not build; use OAuth or a service
account.

**An admin must allow API-token access.** Atlassian documents API-token authentication for the
Rovo MCP server as available only if the organization's admin enabled it (in Atlassian's
security policies). A service account key does nothing until then. OAuth needs no such
setting.

**Not yet verified:** OAuth against `/v2/mcp` (with `audience=api.atlassian.com`, the quirk
for `auth.atlassian.com`) is checked by hand on the preview (epic 109 section 12), as is the
`discover`/execute wording in the agent's instructions, which comes from Atlassian's
supported-tools page, not from a live session.

Sources: Atlassian's Rovo MCP server documentation on support.atlassian.com: "Getting started
with the Atlassian Remote MCP server", "Configuring authentication via API token" and
"Supported tools".

## How it is laid out

```
lid-extension.yaml            the extension: name, title, its integrations
integrations/atlassian.yaml   the integration: credential slot, MCP server, instructions
schemas/                      vendored JSON Schemas (see schemas/README.md)
scripts/validate.py           validates the manifests (what CI runs)
scripts/test.sh, lint.sh      the validator's tests, shellcheck
scripts/vendor-schemas.sh     re-vendors the schemas from lid-profiles
```

The format is specified in
[`docs/extensions.md` in lid-system-docs](https://github.com/heylid/lid-system-docs/blob/main/docs/extensions.md).

## Development

CI (`.github/workflows/ci.yml`) validates the manifests against the JSON Schemas, shellchecks
the scripts and runs `scripts/test.sh`. Locally: `pip install jsonschema pyyaml`, then
`python3 -I scripts/validate.py` and `scripts/test.sh`.

The schemas belong to lid-profiles, which is private, so copies are vendored in `schemas/`.
`validate.py` checks less than lid-profiles' build does (it also checks that `credential` on
an `mcp` entry names a slot, takes no `Authorization` header and covers the server's host,
but not templates, `when` or size limits); a manifest that passes CI can still be refused by
the build.

A change to the slot, a parameter or the integration's name is a breaking change to every
Lid organization using the extension.

## License

MIT, see [`LICENSE`](LICENSE).
