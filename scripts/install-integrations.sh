#!/usr/bin/env bash

set -Eeuo pipefail

readonly CODEGRAPH_PACKAGE="@colbymchenry/codegraph@latest"
readonly CONTEXT7_PACKAGE="@upstash/context7-mcp@latest"
readonly HEROUI_PACKAGE="@heroui/react-mcp@latest"
readonly MAGIC_UI_PACKAGE="@magicuidesign/mcp@latest"
readonly CHROME_DEVTOOLS_PACKAGE="chrome-devtools-mcp@latest"
readonly UI_SKILL_REPOSITORY="nextlevelbuilder/ui-ux-pro-max-skill"

target="auto"
force=0
dry_run=0
install_ui_skill=1
agents=()

usage() {
  cat <<'EOF'
Install the MCP integrations and companion UI skill required by whl.

Usage:
  ./scripts/install-integrations.sh [options]

Options:
  --target <auto|codex|claude|all>
      Select the agent to configure. "auto" configures every supported agent
      CLI found on PATH. Default: auto.
  --force
      Replace existing MCP entries instead of leaving them unchanged.
  --skip-ui-skill
      Do not install the ui-ux-pro-max companion skill.
  --dry-run
      Print the commands without changing the system.
  -h, --help
      Show this help message.

Environment:
  CONTEXT7_API_KEY
      Optional Context7 API key for higher limits and private repositories.
      When set, the key is stored in the selected agent's MCP configuration.

Prerequisites:
  Node.js 22.12 or newer, npm/npx, and at least one of the codex or claude
  CLIs. Chrome DevTools MCP also needs a current Chrome or Chromium browser.
EOF
}

log() {
  printf '%s\n' "$*"
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

print_command() {
  local argument redact_next=0

  printf '  +'
  for argument in "$@"; do
    if ((redact_next)); then
      printf ' %q' '<redacted>'
      redact_next=0
      continue
    fi

    printf ' %q' "$argument"
    if [[ "$argument" == "--api-key" ]]; then
      redact_next=1
    fi
  done
  printf '\n'
}

run() {
  if ((dry_run)); then
    print_command "$@"
  else
    "$@"
  fi
}

while (($# > 0)); do
  case "$1" in
    --target)
      (($# >= 2)) || die "--target requires a value"
      target="$2"
      shift 2
      ;;
    --force)
      force=1
      shift
      ;;
    --skip-ui-skill)
      install_ui_skill=0
      shift
      ;;
    --dry-run)
      dry_run=1
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      die "unknown option: $1"
      ;;
  esac
done

case "$target" in
  auto)
    command_exists codex && agents+=("codex")
    command_exists claude && agents+=("claude")
    ((${#agents[@]} > 0)) || die "neither codex nor claude was found on PATH"
    ;;
  codex | claude)
    command_exists "$target" || die "$target was not found on PATH"
    agents+=("$target")
    ;;
  all)
    command_exists codex || die "codex was not found on PATH"
    command_exists claude || die "claude was not found on PATH"
    agents+=("codex" "claude")
    ;;
  *)
    die "invalid target '$target'; expected auto, codex, claude, or all"
    ;;
esac

command_exists node || die "Node.js is required"
command_exists npm || die "npm is required"
command_exists npx || die "npx is required"

if ! node -e '
  const [major, minor] = process.versions.node.split(".").map(Number);
  process.exit(major > 22 || (major === 22 && minor >= 12) ? 0 : 1);
'; then
  die "Node.js 22.12 or newer is required (found $(node --version))"
fi

agent_names="${agents[*]}"
log "Configuring integrations for: $agent_names"

chrome_found=0
for chrome_command in google-chrome-stable google-chrome chromium chromium-browser; do
  if command_exists "$chrome_command"; then
    chrome_found=1
    break
  fi
done
if [[ "$(uname -s)" == "Darwin" && -x "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ]]; then
  chrome_found=1
fi
if ((chrome_found == 0)); then
  log "Warning: Chrome or Chromium was not found. Install a current browser before using Chrome DevTools MCP."
fi

codegraph_targets=""
for agent in "${agents[@]}"; do
  if [[ -n "$codegraph_targets" ]]; then
    codegraph_targets+=","
  fi
  codegraph_targets+="$agent"
done

log "Installing Codegraph and its MCP configuration..."
run npm install --global "$CODEGRAPH_PACKAGE"
if ((dry_run)); then
  run codegraph install --target="$codegraph_targets" --location=global --yes
else
  command_exists codegraph || die "Codegraph installed but is not available on PATH; open a new shell and rerun this script"
  run codegraph install --target="$codegraph_targets" --location=global --yes
fi

mcp_exists() {
  local agent="$1" name="$2"

  case "$agent" in
    codex)
      codex mcp get "$name" >/dev/null 2>&1
      ;;
    claude)
      claude mcp get "$name" >/dev/null 2>&1
      ;;
  esac
}

remove_mcp() {
  local agent="$1" name="$2"

  case "$agent" in
    codex)
      run codex mcp remove "$name"
      ;;
    claude)
      run claude mcp remove "$name"
      ;;
  esac
}

add_mcp() {
  local agent="$1" name="$2"
  shift 2

  if mcp_exists "$agent" "$name"; then
    if ((force == 0)); then
      log "Leaving existing $agent MCP entry unchanged: $name"
      return
    fi

    log "Replacing $agent MCP entry: $name"
    remove_mcp "$agent" "$name"
  else
    log "Adding $agent MCP entry: $name"
  fi

  case "$agent" in
    codex)
      run codex mcp add "$name" -- "$@"
      ;;
    claude)
      run claude mcp add --scope user "$name" -- "$@"
      ;;
  esac
}

for agent in "${agents[@]}"; do
  context7_command=(npx -y "$CONTEXT7_PACKAGE")
  if [[ -n "${CONTEXT7_API_KEY:-}" ]]; then
    context7_command+=(--api-key "$CONTEXT7_API_KEY")
  fi

  add_mcp "$agent" context7 "${context7_command[@]}"
  add_mcp "$agent" heroui-react npx -y "$HEROUI_PACKAGE"
  add_mcp "$agent" magicuidesign-mcp npx -y "$MAGIC_UI_PACKAGE"
  add_mcp "$agent" chrome-devtools npx -y "$CHROME_DEVTOOLS_PACKAGE"
done

if ((install_ui_skill)); then
  log "Installing the ui-ux-pro-max companion skill..."
  for agent in "${agents[@]}"; do
    skill_agent="$agent"
    [[ "$agent" == "claude" ]] && skill_agent="claude-code"
    run npx --yes skills add "$UI_SKILL_REPOSITORY" \
      --global --agent "$skill_agent" --skill ui-ux-pro-max --yes --copy
  done
fi

log "Installation complete. Restart the configured agent clients to load the MCP servers."
log "Codegraph indexes remain project-local; whl initializes them when needed."
