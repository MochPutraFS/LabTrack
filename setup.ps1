<#
.SYNOPSIS
    Automated local setup script for LabTrack (Windows PowerShell).
.USAGE
    powershell -ExecutionPolicy Bypass -File .\setup.ps1
#>

$ErrorActionPreference = "Stop"

Write-Host "==> LabTrack Automatic Setup" -ForegroundColor Cyan

# 1. Check Python
if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
    throw "Python tidak ditemukan di PATH. Instal Python 3.11+ terlebih dahulu."
}

# 2. Create virtual environment if missing
if (-not (Test-Path ".venv")) {
    Write-Host "[1/5] Membuat virtual environment (.venv)..." -ForegroundColor Yellow
    python -m venv .venv
} else {
    Write-Host "[1/5] Virtual environment (.venv) sudah ada." -ForegroundColor Green
}

$py = ".\.venv\Scripts\python.exe"
$pip = ".\.venv\Scripts\pip.exe"

# 3. Install dependencies
Write-Host "[2/5] Menginstal dependensi dari requirements.txt..." -ForegroundColor Yellow
& $pip install --upgrade pip --quiet
& $pip install -r requirements.txt

# 4. Create .env from .env.example if missing
if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Host "[3/5] File .env dibuat dari .env.example." -ForegroundColor Yellow
    Write-Host "      PENTING: Edit .env (sesuaikan DB_PASSWORD PostgreSQL Anda) lalu tekan Enter untuk lanjut," -ForegroundColor Magenta
    Write-Host "      atau tekan Ctrl+C untuk berhenti dan edit dulu." -ForegroundColor Magenta
    Read-Host "      Tekan Enter jika database labtrack_db dan .env sudah siap"
} else {
    Write-Host "[3/5] File .env sudah ada (tidak ditimpa)." -ForegroundColor Green
}

# 5. Migrate & seed
Write-Host "[4/5] Menjalankan migrasi database..." -ForegroundColor Yellow
& $py manage.py migrate

Write-Host "[5/5] Mengisi data demo sintetis (seed_labtrack)..." -ForegroundColor Yellow
& $py manage.py seed_labtrack

& $py manage.py check

Write-Host ""
Write-Host "Setup selesai! Jalankan server lokal dengan:" -ForegroundColor Green
Write-Host "  .\.venv\Scripts\python.exe manage.py runserver" -ForegroundColor Cyan
Write-Host "Lalu buka: http://127.0.0.1:8000/" -ForegroundColor Cyan
Write-Host "Akun demo: admin_lab / laboran_rpl / mhs_andi (password: LabTrack2026!)" -ForegroundColor Gray
