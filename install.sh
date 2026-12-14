#!/usr/bin/env bash
set -euo pipefail

TARGET_HOME="$HOME"
SKIP_RULES=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target-home)
      TARGET_HOME="$2"
      shift 2
      ;;
    --skip-rules)
      SKIP_RULES=1
      shift
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DST="$TARGET_HOME/.agents/skills"
GEMINI_CFG="$TARGET_HOME/.gemini/config"
AGENTS_FILE="$GEMINI_CFG/AGENTS.md"

mkdir -p "$SKILLS_DST"

for name in viral-video-pipeline viral-copywriting alien-video-director; do
  rm -rf "$SKILLS_DST/$name"
  cp -R "$REPO_ROOT/skills/$name" "$SKILLS_DST/$name"
  echo "[OK] Installed skill: $SKILLS_DST/$name"
done

ASSETS_DST="$SKILLS_DST/viral-video-pipeline/assets"
mkdir -p "$ASSETS_DST"
for folder in knowledge ip_library; do
  rm -rf "$ASSETS_DST/$folder"
  cp -R "$REPO_ROOT/$folder" "$ASSETS_DST/$folder"
  echo "[OK] Synced portable asset bundle: $ASSETS_DST/$folder"
done

if [[ $SKIP_RULES -eq 0 ]]; then
  mkdir -p "$GEMINI_CFG"
  python3 - "$REPO_ROOT/rules/AGENTS.snippet.md" "$AGENTS_FILE" <<'PY'
import re
import sys
from pathlib import Path

snippet = Path(sys.argv[1]).read_text(encoding="utf-8").strip()
agents_path = Path(sys.argv[2])
begin_tag = "<!-- BEGIN:viral-video-skills -->"
end_tag = "<!-- END:viral-video-skills -->"
wrapped = f"{begin_tag}\n{snippet}\n{end_tag}"

if agents_path.exists():
    existing = agents_path.read_text(encoding="utf-8")
    pattern = re.compile(re.escape(begin_tag) + r".*?" + re.escape(end_tag), re.DOTALL)
    if pattern.search(existing):
        updated = pattern.sub(lambda _: wrapped, existing)
    else:
        sep = "\n\n" if existing.strip() else ""
        updated = existing.rstrip() + sep + wrapped + "\n"
else:
    updated = wrapped + "\n"

agents_path.write_text(updated, encoding="utf-8")
print(f"[OK] Updated routing rules idempotently: {agents_path}")
PY
fi

echo ""
echo "=== Dependency Check ==="
for cmd in python3 ffmpeg ffprobe; do
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "[PASS] $cmd -> $(command -v "$cmd")"
  else
    echo "[WARN] $cmd not found in PATH."
  fi
done

echo ""
echo "Done! Open Antigravity and start using viral-video-pipeline."
