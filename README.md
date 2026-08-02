# icm-architect-plugin

Installable Claude Code plugin wrapper for [RinDig/icm-architect](https://github.com/RinDig/icm-architect).

All credit for the skill itself — design, docs, templates — goes to
[RinDig](https://github.com/RinDig). This repo does not reimplement or fork
it; it exists only to make `icm-architect` installable via the Claude Code
plugin system instead of a manual clone. For what the skill does and how to
use it, read the [upstream README](https://github.com/RinDig/icm-architect#readme)
and [SKILL.md](https://github.com/RinDig/icm-architect/blob/main/SKILL.md).

## Install

    claude plugin marketplace add jsbuissnet/icm-architect-plugin
    claude plugin install icm-architect

## Updating the vendored skill

This repo vendors a pinned copy of the upstream skill
(`skills/icm-architect/`, provenance in `skills/icm-architect/.source.json`).
To pull the latest upstream `main`:

    ./scripts/sync-skill.sh
    git add skills/icm-architect
    git commit -m "Sync icm-architect skill to latest upstream"
