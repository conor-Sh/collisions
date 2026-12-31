#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

CONDA="$HOME/miniforge3/Scripts/conda.exe"
if [ ! -f "$CONDA" ]; then
  echo "Miniforge not found at $CONDA"
  echo "Install Miniforge3 for Windows first, or edit CONDA in this script."
  exit 1
fi

if "$CONDA" env list | grep -qE '^collisions[[:space:]]'; then
  echo "Updating existing collisions environment..."
  "$CONDA" env update -n collisions -f environment.yml --prune
else
  echo "Creating collisions environment..."
  "$CONDA" env create -f environment.yml
fi

echo "Registering Jupyter kernel..."
"$CONDA" run -n collisions python -m ipykernel install --user \
  --name collisions --display-name "Python (collisions)"

# Make conda available in Git Bash on future sessions.
if [ -f "$HOME/miniforge3/etc/profile.d/conda.sh" ] \
  && ! grep -q "miniforge3/etc/profile.d/conda.sh" "$HOME/.bashrc" 2>/dev/null; then
  printf '\n# Conda (Miniforge)\n. "$HOME/miniforge3/etc/profile.d/conda.sh"\n' >> "$HOME/.bashrc"
  echo "Added conda initialization to ~/.bashrc"
fi

echo
echo "Setup complete. Close and reopen Git Bash, then run:"
echo "  conda activate collisions"
echo "  jupyter lab"
