# icm-architect-plugin

An unofficial Claude Code plugin that wraps [RinDig/icm-architect](https://github.com/RinDig/icm-architect)
so it installs via `claude plugin install` instead of a manual clone into
`~/.claude/skills/`. That's the entire job of this repo — it adds no
functionality of its own.

## Credit

`icm-architect` — the method, the docs, the templates, all of it — is the
work of [RinDig](https://github.com/RinDig) (Van Clief & McDermott), from
the Interpretable Context Methodology paper
([arXiv:2603.16021](https://arxiv.org/abs/2603.16021)) and the
[Clief Notes](https://www.skool.com/cliefnotes) community. This repo did
not design any part of the skill and claims no credit for it. Read the
[upstream README](https://github.com/RinDig/icm-architect#readme) and
[SKILL.md](https://github.com/RinDig/icm-architect/blob/main/SKILL.md) to
understand what the skill actually does.

## Not official

This plugin is not affiliated with or endorsed by RinDig. It exists only
because there wasn't an official Claude Code plugin at the time this was
made. If RinDig publishes one, install that instead — it's the authoritative
version, and this repo has no reason to keep existing once it ships. This
repo is not guaranteed to keep being maintained past that point.

## Install

    claude plugin marketplace add jsbuissnet/icm-architect-plugin
    claude plugin install icm-architect

## How syncing works

This repo vendors a pinned, unmodified copy of the upstream skill under
`skills/icm-architect/` — provenance (source repo, commit, sync time) is
recorded in `skills/icm-architect/.source.json`. It is never hand-edited;
`scripts/sync-skill.sh` re-fetches the current upstream `main` and replaces
the folder wholesale, so what you get always matches what RinDig published.

To pull the latest upstream version:

    ./scripts/sync-skill.sh
    git add skills/icm-architect
    git commit -m "Sync icm-architect skill to latest upstream"

To see what changed between versions, use GitHub's compare view on the tags,
e.g. `https://github.com/jsbuissnet/icm-architect-plugin/compare/v1.0.0...v1.1.0`.
Each tag message names the upstream commits it spans, so the same view works on
[RinDig/icm-architect](https://github.com/RinDig/icm-architect).

## License

The plugin wrapper (manifests, scripts) is MIT licensed — see `LICENSE`.
The vendored skill under `skills/icm-architect/` carries its own MIT
license from the original author — see `skills/icm-architect/LICENSE`.
