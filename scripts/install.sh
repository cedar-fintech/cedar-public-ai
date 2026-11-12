#!/usr/bin/env bash
# Install the Cedar plugin for your AI assistant.
#
#   curl -fsSL https://raw.githubusercontent.com/cedar-fintech/cedar-public-ai/main/scripts/install.sh | bash
#
# Options (pass after "bash -s --" when piping):
#   --claude-code      Install the Cedar plugin into Claude Code (default when `claude` is installed)
#   --skills-dir DIR   Copy the Cedar skills into DIR (for assistants that read skills from a folder)
#   --zip DIR          Build one .zip per skill in DIR, ready to upload to Claude (Settings > Capabilities > Skills)
#   --ref REF          Branch or tag for --skills-dir / --zip (default: main; Claude Code always uses main)
#   -h, --help         Show this help
set -euo pipefail

REPO="cedar-fintech/cedar-public-ai"
MARKETPLACE="cedar-public-ai"
PLUGIN="cedar"
CONNECTOR_URL="https://fe-server.service.cedar.money/mcp/api/v2/User"
REF="main"
MODE=""
TARGET=""

usage() {
  cat <<'EOF'
Install the Cedar plugin for your AI assistant.

Options:
  --claude-code      Install the Cedar plugin into Claude Code (default when `claude` is installed)
  --skills-dir DIR   Copy the Cedar skills into DIR (for assistants that read skills from a folder)
  --zip DIR          Build one .zip per skill in DIR, ready to upload to Claude (Settings > Capabilities > Skills)
  --ref REF          Branch or tag for --skills-dir / --zip (default: main; Claude Code always uses main)
  -h, --help         Show this help
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --claude-code) MODE="claude-code" ;;
    --skills-dir) MODE="skills-dir"; TARGET="${2:?--skills-dir needs a folder}"; shift ;;
    --zip) MODE="zip"; TARGET="${2:?--zip needs a folder}"; shift ;;
    --ref) REF="${2:?--ref needs a branch or tag}"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
  shift
done

if [ -z "$MODE" ]; then
  if command -v claude >/dev/null 2>&1; then MODE="claude-code"; else MODE="none"; fi
fi

# Fetches the repo (at REF) into a temp folder and prints the path of its skills folder.
fetch_skills() {
  local tmp
  tmp="$(mktemp -d)"
  if command -v git >/dev/null 2>&1; then
    git clone --quiet --depth 1 --branch "$REF" "https://github.com/$REPO.git" "$tmp/repo"
  else
    curl -fsSL "https://codeload.github.com/$REPO/tar.gz/$REF" | tar -xz -C "$tmp"
    mv "$tmp"/cedar-public-ai-* "$tmp/repo"
  fi
  echo "$tmp/repo/plugins/$PLUGIN/skills"
}

connector_help() {
  cat <<EOF

Connect Cedar to your assistant
-------------------------------
Connector URL: $CONNECTOR_URL

1. In your AI assistant, open its settings and add a custom connector (sometimes called an
   MCP server or integration).
2. Paste the connector URL above and save.
3. When asked, sign in to Cedar, choose the business to connect and click Allow.

The assistant can only do what your own role in the business allows. You can remove the
connector at any time. You also find the URL in the Cedar app, under AI Assistant.
EOF
}

case "$MODE" in
  claude-code)
    command -v claude >/dev/null 2>&1 || { echo "Claude Code (the 'claude' command) is not installed." >&2; exit 1; }
    echo "Adding the Cedar marketplace to Claude Code..."
    claude plugin marketplace add "$REPO" || claude plugin marketplace update "$MARKETPLACE"
    echo "Installing the Cedar plugin (skills + connector)..."
    claude plugin install "$PLUGIN@$MARKETPLACE"
    cat <<EOF

Done. Start Claude Code, run /mcp, choose "cedar" and sign in to Cedar to connect your business.
Then ask, for example: "What's waiting for me in Cedar?"
EOF
    ;;
  skills-dir)
    src="$(fetch_skills)"
    mkdir -p "$TARGET"
    for d in "$src"/*/; do
      name="$(basename "$d")"
      rm -rf "${TARGET:?}/$name"
      cp -R "$d" "$TARGET/$name"
      echo "Installed skill: $name"
    done
    echo "Skills copied to $TARGET"
    connector_help
    ;;
  zip)
    command -v zip >/dev/null 2>&1 || { echo "The 'zip' command is needed for --zip." >&2; exit 1; }
    src="$(fetch_skills)"
    mkdir -p "$TARGET"
    out="$(cd "$TARGET" && pwd)"
    for d in "$src"/*/; do
      name="$(basename "$d")"
      rm -f "$out/$name.zip"
      (cd "$src" && zip -qr "$out/$name.zip" "$name")
      echo "Built $out/$name.zip"
    done
    echo
    echo "Upload each zip in Claude: Settings > Capabilities > Skills > Upload skill."
    echo "Upload 'cedar.zip' first: the other skills rely on it."
    connector_help
    ;;
  none)
    echo "Claude Code isn't installed, so there is nothing to install automatically."
    echo "Use --skills-dir DIR or --zip DIR to get the skills for another assistant."
    connector_help
    ;;
esac
