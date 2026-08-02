# icm-architect Plugin Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship this repo as a Claude Code plugin so `claude plugin marketplace add jsbuissnet/icm-architect-plugin` + `claude plugin install icm-architect` gives users the `icm-architect` skill with no manual clone of RinDig/icm-architect.

**Architecture:** Static plugin bundle — `.claude-plugin/plugin.json` + `marketplace.json` manifests, a vendored copy of the upstream skill under `skills/icm-architect/`, a provenance file recording the synced commit, and a manual re-sync script. No runtime code, no test framework — see spec's Testing section (`docs/superpowers/specs/2026-08-02-icm-architect-plugin-design.md`).

**Tech Stack:** Bash, `gh` CLI, JSON manifests. No language runtime.

## Global Constraints

- Do not duplicate upstream `SKILL.md`/README content in our own docs — link to it.
- `skills/icm-architect/` must be a vendored copy, not a git submodule (spec: `claude plugin install` may not init submodules).
- `sync-skill.sh` must fail loud (`set -e`) on any `gh api` error or unexpected upstream shape.
- Plugin/marketplace name: `icm-architect`. Repo: `jsbuissnet/icm-architect-plugin`.

---

### Task 1: Sync script + vendored skill content

**Files:**
- Create: `scripts/sync-skill.sh`
- Create: `skills/icm-architect/.source.json`
- Create (via script): `skills/icm-architect/SKILL.md`, `skills/icm-architect/assets/**`, `skills/icm-architect/references/**`, `skills/icm-architect/LICENSE`

**Interfaces:**
- Produces: `skills/icm-architect/SKILL.md` (frontmatter `name: icm-architect`) — this is what Claude Code's plugin skill loader discovers by directory convention (confirmed against installed `caveman` plugin: `skills/<name>/SKILL.md`, no manifest entry needed).
- Produces: `skills/icm-architect/.source.json` — `{"repo": "RinDig/icm-architect", "commit": "<sha>", "synced_at": "<ISO date>"}`.

- [ ] **Step 1: Write `scripts/sync-skill.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

REPO="RinDig/icm-architect"
DEST="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/skills/icm-architect"

commit_sha="$(gh api "repos/${REPO}/commits/main" --jq '.sha')"

rm -rf "${DEST}"
mkdir -p "${DEST}"

tarball_dir="$(mktemp -d)"
trap 'rm -rf "${tarball_dir}"' EXIT

gh api "repos/${REPO}/tarball/${commit_sha}" > "${tarball_dir}/skill.tar.gz"
tar -xzf "${tarball_dir}/skill.tar.gz" -C "${tarball_dir}"

extracted_dir="$(find "${tarball_dir}" -maxdepth 1 -type d -name "${REPO/\//-}-*")"
if [ -z "${extracted_dir}" ]; then
  echo "sync-skill: could not find extracted ${REPO} directory in tarball" >&2
  exit 1
fi

if [ ! -f "${extracted_dir}/SKILL.md" ]; then
  echo "sync-skill: SKILL.md not found at repo root — upstream layout changed" >&2
  exit 1
fi

cp -R "${extracted_dir}/." "${DEST}/"
rm -rf "${DEST}/.git"

cat > "${DEST}/.source.json" <<EOF
{
  "repo": "${REPO}",
  "commit": "${commit_sha}",
  "synced_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF

echo "Synced ${REPO}@${commit_sha} into ${DEST}"
```

- [ ] **Step 2: Make it executable**

Run: `chmod +x scripts/sync-skill.sh`

- [ ] **Step 3: Run it**

Run: `./scripts/sync-skill.sh`
Expected: prints `Synced RinDig/icm-architect@<sha> into .../skills/icm-architect`, and `skills/icm-architect/SKILL.md`, `assets/`, `references/`, `LICENSE`, `.source.json` now exist.

- [ ] **Step 4: Verify vendored content**

Run: `test -f skills/icm-architect/SKILL.md && head -5 skills/icm-architect/SKILL.md`
Expected: shows frontmatter with `name: icm-architect`.

Run: `cat skills/icm-architect/.source.json`
Expected: valid JSON with `repo`, `commit`, `synced_at`.

- [ ] **Step 5: Commit**

```bash
git add scripts/sync-skill.sh skills/icm-architect
git commit -m "Vendor icm-architect skill via sync script"
```

---

### Task 2: Plugin + marketplace manifests

**Files:**
- Create: `.claude-plugin/plugin.json`
- Create: `.claude-plugin/marketplace.json`

**Interfaces:**
- Consumes: plugin name `icm-architect` (Task 1's vendored skill dir name must match — both are `icm-architect`).
- Produces: manifests discoverable by `claude plugin marketplace add`/`claude plugin install`.

- [ ] **Step 1: Write `.claude-plugin/plugin.json`**

```json
{
  "name": "icm-architect",
  "description": "Design any process, idea, or problem into an ICM (Interpretable Context Methodology) workspace — folder structure as agent architecture. Vendors the icm-architect skill from RinDig/icm-architect.",
  "author": {
    "name": "jsbuissnet",
    "url": "https://github.com/jsbuissnet"
  }
}
```

- [ ] **Step 2: Write `.claude-plugin/marketplace.json`**

```json
{
  "$schema": "https://anthropic.com/claude-code/marketplace.schema.json",
  "name": "icm-architect-plugin",
  "description": "Marketplace for the icm-architect plugin — installs the ICM Architect skill (github.com/RinDig/icm-architect) without cloning it by hand.",
  "owner": {
    "name": "jsbuissnet",
    "url": "https://github.com/jsbuissnet"
  },
  "plugins": [
    {
      "name": "icm-architect",
      "description": "Design any process, idea, or problem into an ICM workspace.",
      "source": "./",
      "category": "productivity"
    }
  ]
}
```

- [ ] **Step 3: Validate JSON syntax**

Run: `python3 -c "import json; json.load(open('.claude-plugin/plugin.json')); json.load(open('.claude-plugin/marketplace.json'))"`
Expected: no output, exit code 0.

- [ ] **Step 4: Commit**

```bash
git add .claude-plugin
git commit -m "Add plugin and marketplace manifests"
```

---

### Task 3: README (install/update instructions only)

**Files:**
- Create: `README.md`

**Interfaces:**
- Consumes: repo path `jsbuissnet/icm-architect-plugin`, plugin name `icm-architect` (Task 2), sync script path `scripts/sync-skill.sh` (Task 1).

- [ ] **Step 1: Write `README.md`**

```markdown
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
```

- [ ] **Step 2: Verify links resolve**

Run: `grep -o 'https://github.com/[^)]*' README.md`
Expected: both URLs point at `RinDig/icm-architect` and `jsbuissnet/icm-architect-plugin`.

- [ ] **Step 3: Commit**

```bash
git add README.md
git commit -m "Add README with plugin install instructions"
```

---

### Task 4: End-to-end validation

**Files:** none created — verification only.

- [ ] **Step 1: Validate plugin structure locally**

Run: `claude plugin validate .`
Expected: passes (no manifest/schema errors). If `claude plugin validate` is not available in this CLI version, fall back to Step 2.

- [ ] **Step 2: Manual marketplace smoke test**

Run: `claude plugin marketplace add .` then `claude plugin install icm-architect`
Expected: install succeeds; `icm-architect` skill is listed as available (e.g. via `claude plugin list` or by asking Claude to use the ICM Architect skill).

- [ ] **Step 3: Record result**

If validation fails, fix the offending manifest/file and re-run Task 2/3 steps before re-testing. No commit needed for this task — it's verification of prior commits.
