# Wedding+ Flutter

## Menjalankan aplikasi

Pastikan backend berjalan pada prefix `/api/v1`.

Android Emulator:
```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://192.168.0.161:3000/api/v1 --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_GOOGLE_WEB_CLIENT_ID
```

Perangkat Android fisik: ganti `10.0.2.2` dengan IP LAN komputer yang menjalankan backend, dan pastikan perangkat serta komputer berada di jaringan yang sama.

Flutter Web: gunakan `http://localhost:3000/api/v1` sebagai `API_BASE_URL`.

## Konfigurasi Google Sign-In Android

1. Di Google Cloud Console, pilih/buat project dan konfigurasikan OAuth consent screen. Untuk pengujian dengan aplikasi berstatus Testing, tambahkan akun Google yang dipakai sebagai test user.
2. Buat OAuth Client ID bertipe **Android** dengan package name `com.example.smart_wedding_planning_system` dan SHA-1 sertifikat signing aplikasi. Untuk debug lokal, SHA-1 bisa dilihat dari Android Studio (`Gradle > app > Tasks > android > signingReport`) atau dengan:
   ```powershell
   keytool -list -v -alias androiddebugkey -keystore "$env:USERPROFILE\.android\debug.keystore" -storepass android -keypass android
   ```
3. Buat OAuth Client ID bertipe **Web application**. Ini adalah audience ID Token; gunakan Client ID Web yang sama sebagai `GOOGLE_SERVER_CLIENT_ID` Flutter dan `GOOGLE_CLIENT_ID` backend. Jangan gunakan Android Client ID untuk kedua nilai ini.
4. Isi `GOOGLE_CLIENT_ID=<Web OAuth Client ID>` pada `backend-wedding-/.env`, lalu jalankan ulang backend. Saat build/run Flutter, teruskan nilai Web Client ID tersebut melalui `--dart-define=GOOGLE_SERVER_CLIENT_ID=...` seperti contoh di atas.

SHA-1 debug dan release berbeda. Untuk distribusi, daftarkan juga SHA-1 dari sertifikat release/Play App Signing. Client ID harus berasal dari Google Cloud Console; jangan menaruh client secret di aplikasi Flutter.

Jangan menyimpan credential asli di source code atau commit ke repository.
