# Vendored schemas

`extension.json` and `integration.json` are copies of `schemas/` in the private
`heylid/lid-profiles` repository, which owns them. They are copied here because this public
repository's CI cannot read a private one. Copy them from the lid-profiles commit this
repository's pinned commit is built against, and name that commit here.

Copied from: heylid/lid-profiles at 75b7d79e01cb9f11bba050a9f909ec553f65a48f (`main`;
`epic-109-mcp-oauth` is not on the remote yet), **plus one local change**: `extension.json` is
unchanged, and `integration.json` gains `credential` on `mcp` (epic 109 contract section 6), the line
`"credential": { "type": "string", "pattern": "^[a-z][a-z0-9_]{0,39}$" }`. lid-profiles'
`main` does not have the field yet. **When lid-profiles merges epic 109,
re-copy both files from its `main` and drop this note**: the copy must then equal lid-profiles'.

`scripts/vendor-schemas.sh` does the copy with `gh` (`LID_PROFILES_REF`, default `main`); re-add
the `credential` line after it until lid-profiles merges epic 109. Re-vendor `integration.json`
from lid-profiles' `epic-109-mcp-oauth` once it is pushed, then from `main` when it merges.
