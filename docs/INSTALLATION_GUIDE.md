# Panduan Instalasi & Build Q-Inspect

## 1. Build Otomatis Android APK via GitHub Actions (Direkomendasikan)
1. Buat repository baru di GitHub dan upload seluruh isi folder `q_inspect/`.
2. Buka tab **Actions** pada repository GitHub Anda.
3. Workflow **Build Q-Inspect APK & Desktop/Web** (`.github/workflows/build-apk.yml`) akan berjalan otomatis saat push, atau klik **Run workflow**.
4. Setelah selesai, unduh artifact **q-inspect-android-apk** untuk mendapatkan file `app-release.apk`, lalu instal di HP Android Anda.
5. Untuk laptop, unduh artifact **q-inspect-windows** (Windows `.exe`) atau **q-inspect-web**.

## 2. Build Lokal di Laptop (Flutter SDK)
Prasyarat: Flutter SDK >= 3.24, Android Studio / SDK (untuk Android), atau Visual Studio C++ Build Tools (untuk Windows Desktop).

```bash
cd q_inspect
flutter create --platforms=android,web,windows,linux .
flutter pub get
flutter test
# Build Android APK:
flutter build apk --release
# Jalankan di Desktop (Windows/Linux):
flutter run -d windows
```

## 3. Catatan Layanan Eksternal & Alternatif Offline
- **OCR Gambar**: Menggunakan `google_mlkit_text_recognition` secara **100% offline/on-device** di Android & iOS (gratis, tanpa API key berbayar). Di Desktop, gunakan import **XLSX / DOCX / CSV** atau input manual pada preview table.
- **Cloud Sync (Opsional)**: Secara default aplikasi berjalan 100% offline. Jika ingin sinkronisasi multi-perangkat, masukkan URL REST API backend tim Anda di menu **Settings -> Optional Cloud Synchronization**.
