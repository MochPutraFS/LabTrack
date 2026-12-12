#!/usr/bin/env bash
# Automated local setup script for LabTrack (Linux / macOS / Git Bash)
set -euo pipefail

echo "==> LabTrack Automatic Setup"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 tidak ditemukan. Instal Python 3.11+ terlebih dahulu." >&2
  exit 1
fi

if [ ! -d ".venv" ]; then
  echo "[1/5] Membuat virtual environment (.venv)..."
  python3 -m venv .venv
else
  echo "[1/5] Virtual environment (.venv) sudah ada."
fi

PY=".venv/bin/python"
PIP=".venv/bin/pip"

echo "[2/5] Menginstal dependensi dari requirements.txt..."
"$PIP" install --upgrade pip -q
"$PIP" install -r requirements.txt

if [ ! -f ".env" ]; then
  cp .env.example .env
  echo "[3/5] File .env dibuat dari .env.example."
  echo "      PENTING: Sesuaikan DB_PASSWORD di .env dan pastikan database 'labtrack_db' sudah dibuat."
  read -r -p "      Tekan Enter untuk lanjut migrasi (atau Ctrl+C untuk berhenti)... "
else
  echo "[3/5] File .env sudah ada (tidak ditimpa)."
fi

echo "[4/5] Menjalankan migrasi database..."
"$PY" manage.py migrate

echo "[5/5] Mengisi data demo sintetis (seed_labtrack)..."
"$PY" manage.py seed_labtrack

"$PY" manage.py check

echo ""
echo "Setup selesai! Jalankan server lokal dengan:"
echo "  .venv/bin/python manage.py runserver"
echo "Lalu buka: http://127.0.0.1:8000/"
echo "Akun demo: admin_lab / laboran_rpl / mhs_andi (password: LabTrack2026!)"
