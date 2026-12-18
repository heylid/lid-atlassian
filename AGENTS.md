# lid-atlassian: agent instructions

The Atlassian extension for [Lid](https://heylid.com): one integration, `atlassian`, that gives
the agent Atlassian's remote MCP server (Jira and Confluence). Manifests only: no code, no
credentials. Lid pins a commit of this repository and ships it built in.

## Read first

- [`README.md`](./README.md): what it does and how it is laid out.
- The extension format: [`docs/extensions.md` in lid-system-docs](https://github.com/heylid/lid-system-docs/blob/main/docs/extensions.md).
- The design: epic [heylid/lid-system-docs#109](https://github.com/heylid/lid-system-docs/issues/109).

## Rules

- **Never print a secret yourself**, not even to check its format: a key, a token, a `.env`
  or credentials file. Load it into an environment variable and check it by its length or by
  a request's status. (Guardrail 7 in
  [CONTRIBUTING](https://github.com/heylid/lid-system-docs/blob/main/CONTRIBUTING.md#guardrails).)
- **Clean up after your tests**: stop every process and remove every container your run
  started, and check (`ps`, `docker ps`) before you report done. A container that was already
  running belongs to other work: never reuse or stop it. (Guardrail 8.)
- **`setup.md` is the setup guide** (`setup:` in `lid-extension.yaml`): at most 16 KiB, no
  templates, a `## Failures` section. Check its steps against Atlassian's current docs when you
  change it; keep it true to the rules below (no personal tokens).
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
