# icm-architect-plugin

Claude Code plugin wrapper for the [icm-architect](https://github.com/RinDig/icm-architect)
skill. Installs the skill through the plugin system — no manual clone.

## Install

    claude plugin marketplace add jsbuissnet/icm-architect-plugin
    claude plugin install icm-architect

## What you get

The `icm-architect` skill as published upstream. See
[RinDig/icm-architect](https://github.com/RinDig/icm-architect) for what it
does and how to use it.

## Updating the vendored skill

This repo vendors a pinned copy of the upstream skill
(`skills/icm-architect/`, provenance in `skills/icm-architect/.source.json`).
To pull the latest upstream `main`:

    ./scripts/sync-skill.sh
    git add skills/icm-architect
    git commit -m "Sync icm-architect skill to latest upstream"
