# PundiSaku

PundiSaku adalah aplikasi Android untuk membantu pencatatan keuangan pribadi. Pengguna dapat mencatat pemasukan dan pengeluaran, melihat statistik berdasarkan periode dan kategori, memindai struk dengan OCR, serta membuat split bill lokal pada perangkat sendiri.

> Status: aplikasi sudah terhubung ke Supabase untuk Auth dan database. Fitur OCR ditujukan untuk Android.

## Tampilan dan rancangan UI/UX

Rancangan acuan tersedia di [Figma CAPSTONE PUNDISAKU](https://www.figma.com/design/fVhQqDuX6qUQ9qZTdiNwCk/CAPSTONE-PUNDISAKU).

Layar utama aplikasi:

- Onboarding dan autentikasi email/password atau Google.
- Transaksi: daftar pemasukan/pengeluaran, filter periode, tambah, ubah, dan hapus.
- Statistik: grafik kategori untuk periode mingguan, bulanan, dan tahunan.
- Scan: foto struk, OCR on-device, review nominal/tanggal, lalu simpan sebagai pengeluaran.
- Split bill lokal: menandai item dan pembagian nominal pada perangkat pengguna tanpa menghubungkan akun teman.
- Profile: edit nama, upload avatar, ubah kata sandi, bantuan, dan logout.

## Fitur dan status implementasi

| Fitur | Status |
| --- | --- |
| Supabase Auth email/password | Selesai |
| Google OAuth | Selesai dan pernah divalidasi melalui Chrome |
| Database transaksi dan RLS | Selesai dan sudah diterapkan ke Supabase |
| CRUD transaksi | Selesai |
| Statistik dinamis | Selesai |
| Scan struk OCR Android | Implementasi selesai; perlu uji kamera fisik |
| Profile dan avatar | Implementasi selesai; Storage avatar perlu migration cloud |
| Testing Android | Unit test dan APK build selesai; replay UI device masih terbatas environment |
| README/release preparation | Selesai |

## Teknologi

- Flutter/Dart
- Supabase Auth, PostgreSQL, Row Level Security, dan Storage
- `supabase_flutter`
- `google_mlkit_text_recognition` untuk OCR Android
- `image_picker` untuk kamera/galeri
- `fl_chart` untuk grafik statistik
- `intl` untuk format tanggal dan Rupiah
- Font Poppins

## Persyaratan

- Flutter SDK yang kompatibel dengan Dart pada `pubspec.yaml`.
- Android SDK dan perangkat Android atau emulator.
- Akun Supabase dan project database.
- Untuk Google Login: Google OAuth Client ID dan konfigurasi provider Google di Supabase.

## Konfigurasi Supabase

Konfigurasi aplikasi memakai compile-time environment variable. Jangan menulis key langsung di source code atau commit secret.

PowerShell:

```powershell
flutter pub get
flutter run -d chrome `
  --web-port 49743 `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Android:

```powershell
flutter run -d YOUR_ANDROID_DEVICE_ID `
  --android-skip-build-dependency-validation `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Untuk database baru, jalankan migration secara berurutan melalui Supabase SQL Editor:

1. [`20261215160000_initial_schema.sql`](supabase/migrations/20261215160000_initial_schema.sql)
2. [`20261218090000_avatars_storage.sql`](supabase/migrations/20261218090000_avatars_storage.sql)

Migration kedua membuat bucket Storage `avatars` dan policy akses berdasarkan user. Auth callback dan Google OAuth dijelaskan di [`supabase/README.md`](supabase/README.md).

## Menjalankan project

```powershell
cd D:\MAGANG\PundiSaku
flutter pub get
flutter analyze --no-pub
flutter test
```

Jalankan Chrome:

```powershell
flutter run -d chrome `
  --web-port 49743 `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Jalankan Android:

```powershell
flutter devices
flutter run -d YOUR_DEVICE_ID `
  --android-skip-build-dependency-validation `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

## Build APK

Debug APK:

```powershell
flutter build apk --debug --android-skip-build-dependency-validation
```

Release APK:

```powershell
flutter build apk --release --android-skip-build-dependency-validation
```

Output berada di `build/app/outputs/flutter-apk/`. Project saat ini menggunakan signing debug untuk build release development; konfigurasi signing production wajib ditambahkan sebelum distribusi publik.

## Struktur project

```text
lib/
├── config/          # Konfigurasi Supabase dari dart-define
├── models/          # Model transaksi dan kategori
├── repositories/    # Query dan CRUD Supabase
├── screens/         # Auth, transaksi, statistik, scan, profile
├── services/        # Auth dan profile service
└── widgets/         # Komponen UI bersama
supabase/
├── migrations/      # Schema, RLS, dan Storage migration
└── README.md        # Dokumentasi database
test/                # Unit test
PROJECT_PLAN.md      # Rencana dan status Run pengerjaan
```

## Model database

- `profiles`: profile tambahan milik user Auth.
- `categories`: kategori global atau kategori milik user.
- `transactions`: pemasukan/pengeluaran milik user.
- `transaction_items`: rincian item struk.
- `receipt_scans`: hasil scan dan status review.
- `split_assignments`: label peserta dan nominal split bill lokal.

Seluruh tabel aplikasi menggunakan RLS berbasis `auth.uid()`. Split bill tidak memiliki foreign key ke akun teman dan tidak mengirim notifikasi atau transfer.

## Testing dan catatan release

- Unit test saat ini mencakup parsing transaksi dan format nominal.
- `flutter build web` berhasil.
- APK debug dan release berhasil dibangun dengan bypass validasi Gradle Flutter.
- Build Android normal masih membutuhkan upgrade Gradle project dari 8.12 ke minimal 8.14 sesuai validasi Flutter.
- Uji kamera/OCR langsung dan CRUD cloud sebaiknya dilakukan pada akun test Supabase, bukan data produksi.
- Sebelum release publik: konfigurasi signing production, aktifkan migration Storage, uji RLS per user, uji Google OAuth production, dan siapkan screenshot device di bagian dokumentasi.

## Lisensi

Lisensi project belum ditentukan.
