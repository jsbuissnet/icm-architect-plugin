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
