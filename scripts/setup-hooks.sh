#!/bin/sh
# Jalankan sekali oleh setiap anggota tim di macOS / Linux / Git Bash:
#   sh scripts/setup-hooks.sh

chmod +x .githooks/commit-msg
git config core.hooksPath .githooks
git config commit.template .gitmessage

echo "✅ Git hooks (.githooks) dan template commit (.gitmessage) berhasil diaktifkan!"
echo "   - Setiap commit wajib memiliki format & penjelasan (commit-msg)."
