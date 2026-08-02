# icm-architect Claude Code plugin — design

## Goal
Let users get the `icm-architect` skill (github.com/RinDig/icm-architect) via
`claude plugin marketplace add` + `claude plugin install`, no manual clone.
Do not duplicate RinDig's README/skill content in our own docs — link to it.

## Architecture
- `.claude-plugin/plugin.json` — plugin manifest (name, description, author).
- `.claude-plugin/marketplace.json` — single-plugin marketplace pointing
  `source: "./"` at this repo, so `claude plugin marketplace add
  jsbuissnet/icm-architect-plugin` then `claude plugin install icm-architect`
  works from a fresh checkout with no submodule init step.
- `skills/icm-architect/` — vendored copy of upstream `SKILL.md`, `assets/`,
  `references/`, `LICENSE`. Vendored (not a git submodule) because
  `claude plugin install` copies the plugin source tree and is not guaranteed
  to run `git submodule update --init` — an uninitialized submodule would
  install as an empty skill directory.
- `skills/icm-architect/.source.json` — provenance manifest: upstream repo
  URL, commit SHA, and sync date. Lets future syncs diff against a known
  baseline instead of guessing what changed upstream.
- `scripts/sync-skill.sh` — pulls the latest `main` tree of
  RinDig/icm-architect via `gh api`, overwrites `skills/icm-architect/`
  (except `.source.json`, which it regenerates), for manual re-sync when
  upstream changes. Not automated/scheduled — run by hand, then reviewed and
  committed like any other change.
- `README.md` — install/update instructions only. No restatement of what the
  skill does beyond one line + a link to upstream.

## Data flow
`sync-skill.sh` → fetches upstream tree → writes `skills/icm-architect/*` →
commit. `claude plugin marketplace add` / `install` → Claude Code reads
`.claude-plugin/*.json` and copies `skills/icm-architect/` into the user's
plugin cache, same as any other plugin skill.

## Error handling
`sync-skill.sh` fails loud (`set -e`) if `gh api` errors or the upstream repo
structure changes shape (e.g. `SKILL.md` moves) — no silent partial sync.

## Testing
One smoke check: `claude plugin validate .` (or manual marketplace add from a
local path) confirms the manifests parse and the skill is discoverable. No
automated test framework needed for a static file bundle.
