#!/usr/bin/env bash
# Starts a Jupyter server on this machine that Google Colab can use as a local runtime.
# Usage: ./start_local_runtime.sh        (PORT=9999 ./start_local_runtime.sh to change port)
set -euo pipefail
cd "$(dirname "$0")"

PORT="${PORT:-8888}"
PYTHON="${PYTHON:-python3}"

"$PYTHON" -c 'import sys; sys.exit(sys.version_info < (3, 11))' || {
  echo "Python 3.11 or newer is required (set PYTHON=/path/to/python3.x)." >&2; exit 1; }

if [ ! -f .venv/.installed ] || [ requirements.txt -nt .venv/.installed ]; then
  echo "Installing packages into .venv (several GB, first run only)..."
  "$PYTHON" -m venv .venv
  .venv/bin/python -m pip install -q torch -r requirements.txt notebook ipywidgets
  touch .venv/.installed
fi

.venv/bin/python -c 'import torch; print("GPU:", torch.cuda.get_device_name(0) if torch.cuda.is_available() else "NONE FOUND - check your NVIDIA driver with nvidia-smi")'

JUPYTER_TOKEN="$(.venv/bin/python -c 'import secrets; print(secrets.token_hex(24))')"
export JUPYTER_TOKEN   # read by Jupyter; a new one is made on every start

echo
echo "In Colab: Connect menu > Connect to a local runtime, then paste this URL:"
echo
echo "    http://localhost:$PORT/?token=$JUPYTER_TOKEN"
echo
echo "Keep it private: it lets whoever holds it run code on this machine. Ctrl+C stops the server."
echo

# Listens on this machine only. The token in the URL is what protects it; allow_origin lets the Colab page connect.
export PATH="$PWD/.venv/bin:$PATH"
exec .venv/bin/python -m jupyter notebook --no-browser \
  --log-level=WARN \
  --ServerApp.ip=127.0.0.1 \
  --ServerApp.port="$PORT" \
  --ServerApp.port_retries=0 \
  --ServerApp.allow_origin='https://colab.research.google.com' \
  --ServerApp.allow_credentials=True
