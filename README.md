# LabTrack

**Sistem Manajemen Inventaris dan Pemeliharaan Aset Laboratorium Berbasis Web**

LabTrack adalah aplikasi web untuk mengelola inventaris laboratorium perguruan tinggi secara terstruktur, *auditable*, dan terintegrasi — mencakup registrasi aset dengan QR Code, peminjaman *Hybrid* (*Online* & *Walk-In*), pelaporan kerusakan, penjadwalan pemeliharaan berkala, dashboard analitik, serta laporan kondisi dan penyusutan Garis Lurus (*Straight-Line*).

> Proyek Mata Kuliah **Rekayasa Perangkat Lunak 2026** — Kelompok 3, Sistem Informasi, FMIPA Universitas Hasanuddin.

---

## Fitur Utama

- **RBAC 3 Peran + Akses Publik QR**: `ADMIN`, `LABORAN`, dan `BORROWER` (registrasi mandiri khusus peminjam), dilengkapi Audit Log (`ADMIN` only) dan halaman QR publik *read-only*.
- **Master Aset, Kategori & Lokasi**: Kode aset otomatis (`LAB-<KAT>-<TAHUN>-<URUT4>`), validasi nilai residu ≤ harga perolehan, riwayat mutasi lokasi, dan penghapusbukuan non-destruktif (`RETIRED`).
- **QR Code & Privasi Scan Publik**: Unduh PNG satuan & cetak massal A4 (grid 3 kolom). Halaman `/scan/<asset_code>/` hanya menampilkan identitas umum aset bagi publik/peminjam (tanpa data peminjam aktif atau harga beli) serta menampilkan **Panel Aksi Cepat Staf** bagi `ADMIN`/`LABORAN`.
- **Peminjaman Hybrid (Online & Walk-In)**:
  - `ONLINE`: pengajuan (`PENDING`) → persetujuan (`APPROVED`) → serah terima (`ACTIVE`) atau *Setujui & Serahkan*, batas durasi maksimal `14` hari (`LOAN_MAX_DURATION_DAYS`).
  - `WALK_IN`: pencatatan cepat langsung `ACTIVE` (bisa ditautkan ke akun terdaftar atau input manual).
  - Anti *double-booking* dengan transaksi atomik dan `select_for_update()`.
  - Deteksi otomatis `OVERDUE` (termasuk perintah `python manage.py sync_overdue`).
  - Inspeksi pengembalian per item; kondisi `MAJOR_DAMAGE` otomatis membuat tiket `DamageReport`.
- **Kerusakan & Pemeliharaan Berkala**: Siklus tiket kerusakan (`REPORTED` → `VERIFIED` → `IN_REPAIR` → `RESOLVED`/`UNREPAIRABLE`), jadwal rutin (`ONCE`/`MONTHLY`/`QUARTERLY`/`SEMI_ANNUAL`/`ANNUAL`) dengan penanda `OVERDUE` & `H-7`, serta riwayat biaya pemeliharaan.
- **Dashboard Analitik & Laporan**: 3 grafik Chart.js 4, kalkulasi penyusutan Garis Lurus berbasis `Decimal`, serta ekspor **CSV (UTF-8 BOM)** dan **PDF (ReportLab)**.

---

## Tech Stack

| Komponen | Teknologi |
| :--- | :--- |
| Backend | Python 3.11+ · Django 5.1+ (arsitektur MVT + Service Layer) |
| Database | PostgreSQL 15+ (`psycopg[binary]`) |
| Frontend | Django Templates · Tailwind CSS (Play CDN) · Vanilla JS |
| Visualisasi | Chart.js 4.x |
| QR & Media | `qrcode` · `Pillow` |
| Laporan | `csv` (UTF-8 BOM) · `reportlab` (PDF) |
| Config & Test | `python-dotenv` · Django `TestCase` |

---

## Quick Start (Setup Otomatis)

### Prasyarat
- **Python 3.11+**
- **PostgreSQL 15+** aktif di `localhost:5432` dengan database kosong bernama `labtrack_db`:
  ```sql
  CREATE DATABASE labtrack_db;
  ```

### 1. Clone Repositori
```bash
git clone https://github.com/MochPutraFS/LabTrack.git
cd LabTrack
```

### 2. Jalankan Script Setup Otomatis

**Windows (PowerShell):**
```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

**Linux / macOS / Git Bash:**
```bash
chmod +x setup.sh
./setup.sh
```

Script di atas akan secara otomatis:
1. Membuat virtual environment `.venv` (jika belum ada).
2. Menginstal seluruh paket di `requirements.txt`.
3. Menyalin `.env.example` → `.env` (jika belum ada, tanpa menimpa `.env` lama) dan memberi jeda agar Anda menyesuaikan `DB_PASSWORD`.
4. Menjalankan `migrate`, mengisi data demo sintetis (`seed_labtrack`), dan menjalankan `manage.py check`.

### 3. Jalankan Server Lokal

**Windows:**
```powershell
.\.venv\Scripts\python.exe manage.py runserver
```

**Linux / macOS:**
```bash
.venv/bin/python manage.py runserver
```

Buka **`http://127.0.0.1:8000/`** di browser.

---

## Instalasi Manual (Alternatif)

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
# Edit .env dan sesuaikan DB_PASSWORD PostgreSQL Anda
python manage.py migrate
python manage.py seed_labtrack
python manage.py runserver
```

---

## Restore Dump Database (`labtrack_db.sql`)

Repositori menyertakan dump PostgreSQL berisi skema dan data demo sintetis pada [`labtrack_db.sql`](labtrack_db.sql) (diekspor dari PostgreSQL 18.6). Jika ingin langsung me-restore tanpa `migrate` + `seed_labtrack`:

```bash
psql -U postgres -d labtrack_db -f labtrack_db.sql
```

---

## Akun Demo Sintetis

Seluruh akun demo dari `seed_labtrack` bersifat fiktif dengan kata sandi standar: **`LabTrack2026!`**

| Username | Email | Peran | Keterangan |
| :--- | :--- | :--- | :--- |
| `admin_lab` | `admin.lab@labtrack.local` | `ADMIN` | Kepala Laboratorium (akses penuh + Manajemen User & Audit Log) |
| `laboran_rpl` | `rina.laboran@labtrack.local` | `LABORAN` | Staf Lab RPL & Basis Data |
| `laboran_jar` | `dimas.laboran@labtrack.local` | `LABORAN` | Staf Lab Jaringan & IoT |
| `mhs_andi` | `andi.mhs@labtrack.local` | `BORROWER` | Mahasiswa sintetis (`H071241001`) |
| `dosen_sari` | `sari.dosen@labtrack.local` | `BORROWER` | Dosen sintetis (`NIP-19890512004`) |

---

## Perintah Penting & Pengujian

```powershell
# Validasi konfigurasi Django
python manage.py check

# Jalankan seluruh automated test (36 test case, mencakup TC-01 s.d. TC-32)
python manage.py test -v 2

# Sinkronisasi status pinjaman terlambat (opsional untuk cron / Task Scheduler harian)
python manage.py sync_overdue
```

---

## Struktur Proyek

```text
LabTrack/
├── config/                 # Konfigurasi Django (settings, urls, wsgi, asgi)
├── apps/
│   ├── core/               # Base model, RBAC permissions, AuditLog, template tags
│   ├── accounts/           # Custom User, autentikasi, profil, manajemen user
│   ├── inventory/          # Category, Location, Asset, QR Code, seed_labtrack
│   ├── loans/              # Hybrid Online & Walk-In loans, sync_overdue
│   ├── maintenance/        # DamageReport, MaintenanceSchedule, MaintenanceLog
│   └── reports/            # Dashboard Chart.js, penyusutan Garis Lurus, CSV/PDF
├── templates/              # Django templates (Tailwind CSS)
├── static/                 # CSS kustom, JS dashboard, logo SVG
├── labtrack_db.sql         # Dump PostgreSQL (skema + data demo sintetis)
├── setup.ps1               # Script setup otomatis (Windows PowerShell)
├── setup.sh                # Script setup otomatis (Linux/macOS/Git Bash)
├── .env.example            # Template variabel lingkungan
├── requirements.txt        # Dependensi Python
└── manage.py
```

---

## Catatan Keamanan

- Jangan pernah meng-commit file `.env` yang berisi credential lokal/produksi.
- Pastikan nilai `DEBUG=False`, `SECRET_KEY` acak yang kuat, dan `ALLOWED_HOSTS` dikonfigurasi sebelum deployment produksi.
- Seluruh data sampel pada `seed_labtrack` dan `labtrack_db.sql` menggunakan data sintetis.
