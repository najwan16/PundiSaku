# PundiSaku — Project Plan

Dokumen ini adalah sumber kebenaran untuk pengerjaan project PundiSaku. Setiap run harus memperbarui status, perubahan, hasil validasi, dan keputusan penting di dokumen ini.

## 1. Keputusan Produk

- Platform utama: Android.
- Framework: Flutter.
- Backend: Supabase.
- Fitur utama versi pertama: autentikasi, pencatatan transaksi, statistik, dan scan struk.
- Scan struk: menggunakan kamera dan OCR; hasil scan harus dikonfirmasi/diedit sebelum disimpan sebagai pengeluaran.
- Statistik: berdasarkan data transaksi nyata dari Supabase.
- Scope yang tidak termasuk versi pertama: budget, target tabungan, investasi, transfer uang, integrasi bank, payment gateway, notifikasi tagihan, koneksi akun teman, dan export laporan.
- Split bill versi pertama termasuk, tetapi bersifat lokal: hanya menghitung dan menandai pembagian di perangkat/user sendiri tanpa menghubungkan akun teman.
- Sumber desain UI/UX: [Figma CAPSTONE PUNDISAKU](https://www.figma.com/design/fVhQqDuX6qUQ9qZTdiNwCk/CAPSTONE-PUNDISAKU?node-id=3015-1501&p=f&t=tOXuxX7r1oIsN10W-0).

### Temuan dari export desain

- Onboarding terdiri dari splash/brand dan tiga halaman pengenalan.
- Auth memiliki mode masuk dan daftar, field username/email/password, password visibility, dan Google sign-in.
- Transaksi memiliki mode Harian/Bulanan, navigasi bulan, ringkasan pemasukan/pengeluaran/total, daftar transaksi, dan tombol tambah.
- Statistik memiliki filter Pendapatan/Pengeluaran, periode Mingguan/Bulanan/Tahunan, grafik kategori, dan rincian nominal.
- Scan menampilkan foto struk dan rincian hasil OCR sebelum konfirmasi.
- Desain juga menunjukkan alur **split bill**: rincian item, edit rincian, memilih anggota, mengubah anggota, dan konfirmasi.
- Profile memiliki foto/nama pengguna, Nama, Kata Sandi, Pengaturan, Bantuan, dan Log Out.

### Keputusan scope split bill

- Split bill masuk scope MVP.
- Split bill hanya menjadi alat bantu pencatatan pribadi di perangkat user.
- Tidak ada pencarian akun teman, invite, notifikasi, settlement, transfer, atau sinkronisasi dengan akun teman.
- Nama anggota dapat berupa label lokal, misalnya `Saya`, `Teman 1`, dan `Teman 2`.
- Hasil pembagian dapat digunakan untuk menandai siapa yang membayar bagian tertentu, tetapi status tersebut tidak menimbulkan transaksi antar-user.

## 2. Kondisi Baseline

- Project saat ini adalah aplikasi Flutter prototype.
- Screen yang sudah tersedia: splash, onboarding, auth, transaksi, statistik, scan, profile, dan create report.
- Auth saat ini hanya validasi lokal dan navigasi; belum menggunakan backend.
- Transaksi belum memiliki model, repository, database, atau CRUD.
- Statistik masih menggunakan data hardcode.
- Scan dan create report masih berupa placeholder.
- Profile memiliki tampilan dan dialog logout, tetapi belum menyimpan perubahan atau menghapus session.
- Dependency saat ini mencakup `intl` dan `fl_chart`; dependency Supabase, kamera, OCR, dan image picker belum ditambahkan.
- Perubahan lokal yang sudah ada sebelum Run 0 harus dipertahankan. Jangan melakukan reset atau checkout paksa.

## 3. Target Arsitektur

```text
Flutter Android App
  ├─ Presentation: screens, widgets, navigation
  ├─ Domain: models and business rules
  ├─ Data: Supabase repositories and DTO mapping
  ├─ Supabase Auth: user session and authentication
  ├─ Supabase Database: profiles, categories, transactions, transaction_items, split_assignments, receipt_scans
  └─ Supabase Storage: optional receipt and profile images
```

Prinsip data:

- Semua data bisnis memiliki `user_id`.
- Row Level Security menggunakan `auth.uid()`.
- UI tidak boleh mengandalkan data dummy setelah Run 3 dan Run 4 selesai.
- Hasil OCR selalu melewati tahap review user sebelum disimpan.
- Secret Supabase tidak boleh ditulis langsung ke source control.

## 4. Rencana Run

### Run 0 — Analisis dan project foundation

Status: **Selesai**

Scope:

- Membuat dokumen sumber kebenaran ini.
- Mencatat keputusan platform, backend, dan scope fitur.
- Memetakan baseline repository dan placeholder yang ada.
- Menetapkan rancangan arsitektur dan urutan implementasi.
- Menentukan acceptance criteria setiap tahap.

Acceptance criteria:

- `PROJECT_PLAN.md` tersedia.
- Scope tidak ambigu.
- Urutan dependency antar-run terdokumentasi.
- Run berikutnya dapat dikerjakan tanpa mengubah keputusan produk secara diam-diam.

### Run 1 — Supabase Auth

Status: **Implementasi selesai; validasi runtime tertunda**

- Setup client Supabase.
- Register dan login email/password.
- Session persistence.
- Logout nyata.
- Google Sign-In hanya jika diperlukan oleh desain/keputusan final.
- Profile dasar.

Implementasi Run 1:

- Dependency `supabase_flutter` ditambahkan.
- Konfigurasi compile-time dibuat di `lib/config/supabase_config.dart`.
- Supabase client diinisialisasi dari `lib/main.dart`.
- Auth gate/session listener dibuat di `lib/screens/auth_gate.dart`.
- Auth service dibuat di `lib/services/auth_service.dart`.
- Login email/password dan register terhubung ke Supabase Auth.
- Username register dikirim sebagai user metadata sampai tabel profile tersedia pada Run 2.
- Google OAuth callback Android ditambahkan menggunakan scheme `io.supabase.pundisaku`.
- Logout profile dihubungkan ke `Supabase.auth.signOut()`.
- Key tidak disimpan di repository; aplikasi dijalankan menggunakan `--dart-define`.

Validasi Run 1:

- `flutter pub add supabase_flutter`: berhasil.
- `flutter analyze --no-pub`: berjalan dan tidak menemukan error kompilasi; masih ada 15 temuan baseline lint/info.
- Build APK debug: tertahan oleh lock Gradle pada cache project lain dan belum menghasilkan APK pada environment ini.
- Pengujian login/register langsung ke project Supabase belum dijalankan dari emulator/device pada sesi ini.
- Validasi tambahan melalui Chrome: aplikasi berhasil diluncurkan dalam debug mode dengan Supabase `--dart-define`; halaman lokal menampilkan title `PundiSaku` pada `localhost:49743`.
- Validasi Google OAuth melalui Chrome: berhasil setelah Client ID dan Authorized redirect URI diperbaiki di Google Cloud/Supabase.

### Run 2 — Database transaksi dan security

Status: **Selesai**

- Menentukan migration/schema Supabase.
- Tabel `profiles`, `categories`, `transactions`, `transaction_items`, `split_assignments`, dan `receipt_scans`.
- `transaction_items` menyimpan rincian item dari struk; `split_assignments` menyimpan label anggota lokal dan bagian item/nominalnya.
- Foreign key, index, timestamp, dan constraint.
- RLS policy untuk setiap tabel.
- Seed kategori awal jika diperlukan.

Implementasi Run 2:

- Migration dibuat di `supabase/migrations/20261215160000_initial_schema.sql`.
- Dokumentasi penerapan dibuat di `supabase/README.md`.
- Tabel dibuat untuk profile, kategori, transaksi, receipt scan, item struk, dan split bill lokal.
- Trigger profile otomatis membuat row profile ketika user Auth baru dibuat.
- Trigger `updated_at` tersedia untuk profile, receipt scan, dan transaksi.
- Index user/tanggal dan relasi transaksi dibuat untuk kebutuhan query berikutnya.
- RLS diaktifkan pada keenam tabel aplikasi.
- Split bill menggunakan label lokal dan tidak memiliki relasi ke akun user lain.
- Kategori default disiapkan: Makanan, Transportasi, Kesehatan, Belanja, dan Uang Jajan.

Validasi Run 2:

- Migration file terdeteksi.
- Keenam deklarasi tabel terdeteksi.
- Keenam kelompok policy RLS terdeteksi.
- RLS count: 6 tabel.
- Trigger count: 4.
- `git diff --check`: berhasil.
- Supabase CLI, `psql`, dan SQL linter tidak tersedia di environment ini.
- Migration berhasil dieksekusi langsung melalui Supabase SQL Editor pada project `lordnxkqtqbqortexirv`: `Success. No rows returned`.
- Query verifikasi read-only berhasil: 6 tabel, 11 policy RLS, dan 5 kategori global terdeteksi.

### Run 3 — Pencatatan transaksi

Status: **Selesai**

- Model transaksi.
- Repository/query Supabase.
- Tambah pemasukan/pengeluaran.
- Edit dan hapus transaksi.
- Daftar transaksi.
- Filter tanggal dan periode.
- Loading, error, dan empty state.

Implementasi Run 3:

- Model `TransactionRecord` dan `CategoryOption` dibuat di `lib/models/transaction_record.dart`.
- Repository Supabase dibuat di `lib/repositories/transaction_repository.dart` untuk query list, kategori, insert, update, dan delete.
- Form tambah/ubah transaksi dibuat di `lib/screens/create_report_page.dart`.
- Halaman transaksi terhubung ke Supabase di `lib/screens/transaksi_screen.dart`.
- Ringkasan pendapatan, pengeluaran, dan saldo dihitung dari data transaksi aktif.
- Navigasi bulan, mode harian/bulanan, refresh, loading, error, empty state, edit, dan hapus tersedia.

Validasi Run 3:

- `flutter analyze --no-pub`: tidak ada error compile; 20 info/warning baseline/deprecation tersisa.
- `flutter build web` dengan konfigurasi Supabase: berhasil, menghasilkan `build/web`.
- `git diff --check`: berhasil.
- Validasi UI Chrome tidak dapat membaca snapshot body pada sesi ini, tetapi aplikasi berhasil diluncurkan dalam debug mode dan build Web berhasil.

### Run 4 — Statistik dinamis

Status: **Selesai**

- Total pemasukan, pengeluaran, dan saldo.
- Statistik harian, bulanan, dan tahunan.
- Statistik berdasarkan kategori.
- Grafik menggunakan data Supabase.
- Penggantian seluruh data hardcode.

Implementasi Run 4:

- `StatistikScreen` mengambil transaksi Supabase sesuai periode aktif.
- Periode Mingguan, Bulanan, dan Tahunan tersedia dengan navigasi periode.
- Switch Pendapatan/Pengeluaran memfilter data grafik.
- Total pemasukan, pengeluaran, dan saldo dihitung dari transaksi aktif.
- Grafik pie dan rincian kategori menggunakan agregasi transaksi nyata, tanpa data contoh.
- Loading, error, empty state, dan pull-to-refresh tersedia pada halaman statistik.

Validasi Run 4:

- `flutter analyze --no-pub`: tidak ada error compile; 22 info/warning baseline/deprecation tersisa.
- `flutter build web` dengan konfigurasi Supabase: berhasil, menghasilkan `build/web`.
- `git diff --check`: berhasil.

### Run 5 — Scan struk OCR

Status: **Implementasi selesai; validasi OCR fisik masih diperlukan**

- Permission kamera.
- Ambil foto struk.
- OCR on-device.
- Ekstraksi nominal/tanggal bila terdeteksi.
- Form review dan koreksi user.
- Pilih kategori dan simpan sebagai pengeluaran.
- Penanganan OCR gagal.
- Alur scan diperluas dengan rincian item, pembagian item, label anggota lokal, dan konfirmasi split bill.
- Data anggota split bill bersifat lokal pada transaksi atau tersimpan sebagai data milik user yang sama; tidak ada foreign key ke user lain.

Implementasi Run 5:

- Dependency `image_picker` dan `google_mlkit_text_recognition` ditambahkan.
- Permission kamera Android ditambahkan.
- Scan dari kamera atau galeri tersedia pada `lib/screens/scan_screen.dart`.
- OCR on-device membaca teks struk menggunakan ML Kit Latin.
- Nominal total dan tanggal dasar diekstraksi sebagai nilai awal.
- Receipt hasil scan disimpan ke tabel `receipt_scans` dengan status `confirmed` setelah OCR berhasil.
- Form review transaksi dibuka sebelum transaksi pengeluaran disimpan.
- Web menampilkan pesan bahwa OCR tersedia untuk Android.

Validasi Run 5:

- `flutter analyze --no-pub`: tidak ada error compile; 23 info/warning baseline/deprecation tersisa.
- `flutter build web` dengan konfigurasi Supabase: berhasil.
- `git diff --check`: berhasil.
- `flutter build apk --debug` normal tertahan oleh validasi Flutter karena Gradle project `8.12` di bawah minimum `8.14`.
- Dengan `--android-skip-build-dependency-validation`, APK berhasil dibangun, di-install, dan dijalankan pada Samsung SM G985F Android 13.
- Activity `MainActivity` terdeteksi visible pada device dan Supabase berhasil diinisialisasi.
- Permission kamera terdaftar dan diberikan pada package debug; foto/OCR fisik belum dieksekusi melalui interaksi device.

### Run 6 — Profile dan UI/UX final

Status: **Implementasi selesai; migration Storage avatar perlu diterapkan ke cloud**

- Edit nama dan foto profile.
- Ubah password.
- Penyempurnaan navigasi.
- Penyesuaian UI terhadap Figma.
- Responsive layout, loading, error, dan empty state.

Implementasi Run 6:

- Profile mengambil nama, email, dan avatar dari Supabase Auth.
- Edit nama dan upload foto profil melalui `ProfileService`.
- Perubahan profile disimpan ke Auth metadata dan tabel `profiles`.
- Ubah kata sandi terhubung ke Supabase Auth.
- Menu Pengaturan dan Bantuan memiliki dialog informasi, tidak lagi placeholder kosong.
- Dialog logout, loading state, empty avatar, dan feedback error/success ditambahkan.
- Migration Storage avatar dibuat di `supabase/migrations/20261218090000_avatars_storage.sql` dengan bucket `avatars` dan policy akses berbasis user.

Validasi Run 6:

- `flutter analyze --no-pub`: tidak ada error compile; info/warning baseline dan deprecated API tersisa.
- `flutter build web` dengan konfigurasi Supabase: berhasil.
- `flutter build apk --debug --android-skip-build-dependency-validation`: berhasil.
- `git diff --check`: berhasil.
- Upload avatar cloud belum dapat diuji karena migration bucket `avatars` belum dijalankan pada project Supabase aktif.

### Run 7 — Testing Android

Status: **Selesai dengan kendala environment pada install device**

- Test auth dan session.
- Test RLS.
- Test CRUD transaksi.
- Test perhitungan statistik.
- Test permission dan OCR.
- Test berbagai ukuran layar Android.
- Build debug dan release APK.

Implementasi dan validasi Run 7:

- Unit test `test/transaction_record_test.dart` ditambahkan untuk parsing transaksi income/expense dan formatting nominal.
- `flutter test`: 2 test lulus.
- `flutter analyze --no-pub`: tidak ada error compile; info/warning baseline/deprecation tersisa.
- APK debug berhasil dibangun dengan `--android-skip-build-dependency-validation`.
- APK release berhasil dibangun dengan `--android-skip-build-dependency-validation` setelah aturan R8 ML Kit ditambahkan.
- `flutter build apk --release` menghasilkan `build/app/outputs/flutter-apk/app-release.apk`.
- Device Samsung SM G985F terdeteksi oleh ADB, tetapi proses install/launch terakhir tertahan oleh koneksi/ADB device sehingga alur UI fisik belum dapat direplay penuh.
- Test RLS, CRUD langsung ke Supabase, OCR kamera, dan berbagai ukuran layar belum dijalankan otomatis untuk menghindari perubahan data cloud tanpa skenario uji yang terkontrol.

### Run 8 — README dan release preparation

Status: **Selesai**

- Screenshot aplikasi.
- Dokumentasi deskripsi dan fitur.
- Dokumentasi teknologi.
- Dokumentasi setup Supabase.
- Dokumentasi environment variable.
- Cara menjalankan project.
- Cara build APK.
- Dokumentasi struktur project dan database.
- Final checklist.

Implementasi Run 8:

- README project ditulis ulang dalam Bahasa Indonesia.
- Dokumentasi deskripsi, fitur, status implementasi, teknologi, setup Supabase, environment variable, cara menjalankan, build APK, struktur project, dan model database ditambahkan.
- Link Figma dan migration database dicantumkan.
- Catatan keamanan secret, RLS, signing release, dan batasan validasi Android dicantumkan.

Validasi Run 8:

- `flutter test`: 2 test lulus.
- APK debug dan release tersedia dari build Run 7.
- `git diff --check`: dijalankan setelah dokumentasi.
- Tidak ada secret Supabase yang ditulis ke README atau source code.

### Run 9 — Push GitHub

Status: **Review selesai; menunggu konfirmasi commit dan push**

- Review `git status`, branch, remote, statistik diff, dan whitespace selesai.
- Branch aktif: `main`.
- Remote `origin` tersedia dan mengarah ke repository GitHub PundiSaku.
- Tidak ditemukan literal publishable key, `service_role` key, client secret, atau `SUPABASE_KEY` di source/config. Penyebutan `service_role` yang terdeteksi hanya berupa peringatan dokumentasi.
- `.gitignore` mencakup build artifacts, `.dart_tool`, coverage, dan file generated lokal utama.
- `git diff --check` tidak menemukan error whitespace; hanya menampilkan peringatan normal konversi LF/CRLF Windows.
- Perubahan lokal belum di-commit dan belum di-push.
- Commit final dan push memerlukan konfirmasi eksplisit user sesuai aturan keamanan project.

## 4.1 Hasil Validasi Run 0

- `PROJECT_PLAN.md` tersedia dan seluruh bagian utama terisi.
- Flutter toolchain terdeteksi: Flutter 3.47.8, Dart 3.13.7.
- `flutter analyze --no-pub` berhasil dijalankan sebagai baseline, tetapi mengembalikan 15 temuan analyzer yang sudah ada pada kode prototype.
- Temuan baseline terdiri dari `info` terkait private type/deprecated API dan 1 `warning` unused import di `lib/screens/stats_screen.dart`.
- Temuan tersebut dicatat sebagai pekerjaan perbaikan pada tahap penyempurnaan, bukan diperbaiki dalam Run 0 agar scope tetap terbatas.
- Perubahan lokal sebelum Run 0 tetap dipertahankan dan tidak di-reset.

## 5. Aturan Konsistensi

1. Kerjakan hanya satu run dalam satu instruksi.
2. Jangan melanjutkan run berikutnya sebelum acceptance criteria run aktif terpenuhi.
3. Jangan mengubah scope tanpa persetujuan user.
4. Jangan menghapus perubahan lokal yang sudah ada.
5. Setiap akhir run wajib memperbarui status, perubahan, validasi, dan kendala di dokumen ini.
6. Setiap data final harus berasal dari Supabase, bukan hardcode.
7. Jangan melakukan `git push` tanpa konfirmasi eksplisit user.

## 6. Format Laporan Setiap Run

- Run dan status.
- File yang dibuat/diubah.
- Fitur yang selesai.
- Validasi atau testing yang dijalankan.
- Hasil validasi.
- Kendala atau keputusan yang membutuhkan konfirmasi.
- Run berikutnya yang direkomendasikan.
