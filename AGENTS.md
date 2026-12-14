# lid-atlassian: agent instructions

The Atlassian extension for [Lid](https://heylid.com): one integration, `atlassian`, that gives
the agent Atlassian's remote MCP server (Jira and Confluence). Manifests only: no code, no
credentials. Lid pins a commit of this repository and ships it built in.

## Read first

- [`README.md`](./README.md): what it does and how it is laid out.
- The extension format: [`docs/extensions.md` in lid-system-docs](https://github.com/heylid/lid-system-docs/blob/main/docs/extensions.md).
- The design: epic [heylid/lid-system-docs#109](https://github.com/heylid/lid-system-docs/issues/109).

## Rules

- **No secrets here, ever.** A manifest names a credential slot; the user connects a credential.
- **A change to the slot name, a parameter or the integration's name is a breaking change** for
  every organization using the extension: Lid refuses to pin it without a migration.
- **Personal API tokens are not supported** (they use Basic auth, which the slot's `Bearer`
  placement can't produce). Don't add a `basic` placement.
- **The MCP endpoint is the one Atlassian documents as current** (`/v2/mcp` today). Check
  support.atlassian.com (Rovo MCP server) before changing it.
- **`schemas/` is vendored** from lid-profiles (private): see `schemas/README.md`. Re-vendor
  with `scripts/vendor-schemas.sh` when lid-profiles' schemas change, and update the commit
  named there.
- Run `python3 -I scripts/validate.py` (needs `pip install jsonschema pyyaml`) and
  `scripts/test.sh` before pushing. CI runs both and shellcheck.
- Work on a branch, never on `main`. PRs are squash-merged after a human approves.
