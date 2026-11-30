#!/usr/bin/env bash
# Jalankan OpenCode sebagai web server (cocok untuk GitHub Codespaces).
# Di Codespaces: buka tab "Ports", klik alamat port 4096 untuk membuka Web UI.
set -euo pipefail

export PATH="$HOME/.opencode/bin:$PATH"

if ! command -v opencode >/dev/null 2>&1; then
  echo "opencode belum terinstall, menginstall..."
  curl -fsSL https://opencode.ai/v2/install | bash
  export PATH="$HOME/.opencode/bin:$PATH"
fi

# OPENCODE_PASSWORD bisa diatur lewat Codespaces Secrets agar password tetap.
# Jika kosong, OpenCode akan membuat password baru dan menampilkannya di log.
exec opencode serve --hostname 0.0.0.0 --port "${OPENCODE_SERVER_PORT:-4096}"
