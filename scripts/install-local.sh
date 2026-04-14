#!/usr/bin/env bash
set -euo pipefail

PLUGIN_NAME="pr-review-toolkit"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="$HOME/plugins/$PLUGIN_NAME"
MARKETPLACE_DIR="$HOME/.agents/plugins"
MARKETPLACE_FILE="$MARKETPLACE_DIR/marketplace.json"

mkdir -p "$HOME/plugins" "$MARKETPLACE_DIR"

if [ -L "$TARGET_DIR" ]; then
  rm "$TARGET_DIR"
elif [ -e "$TARGET_DIR" ]; then
  echo "Refusing to replace existing non-symlink path: $TARGET_DIR" >&2
  echo "Move it aside or remove it manually, then rerun this installer." >&2
  exit 1
fi
ln -s "$REPO_ROOT" "$TARGET_DIR"

python3 - <<'PY'
import json
from pathlib import Path

marketplace_file = Path.home() / '.agents' / 'plugins' / 'marketplace.json'
marketplace_file.parent.mkdir(parents=True, exist_ok=True)

entry = {
    'name': 'pr-review-toolkit',
    'source': {
        'source': 'local',
        'path': './plugins/pr-review-toolkit',
    },
    'policy': {
        'installation': 'AVAILABLE',
        'authentication': 'ON_INSTALL',
    },
    'category': 'Productivity',
}

if marketplace_file.exists():
    data = json.loads(marketplace_file.read_text())
else:
    data = {
        'name': 'local-plugins',
        'interface': {'displayName': 'Local Plugins'},
        'plugins': [],
    }

plugins = data.setdefault('plugins', [])
plugins = [p for p in plugins if p.get('name') != entry['name']]
plugins.append(entry)
data['plugins'] = plugins

data.setdefault('name', 'local-plugins')
data.setdefault('interface', {'displayName': 'Local Plugins'})

marketplace_file.write_text(json.dumps(data, indent=2) + '\n')
PY

echo "Installed $PLUGIN_NAME as a local Codex plugin. Restart Codex, open Plugins, choose your local marketplace, click Install on PR Review Toolkit, and start a new thread before testing the plugin."
