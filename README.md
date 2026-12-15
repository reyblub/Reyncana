# Reyncana 2.0

Aplikasi Flutter untuk Android dengan tampilan gelap bergaya iOS, jadwal latihan, katalog 1.324 gerakan, jurnal, riwayat sesi, dan progres. Antarmuka menggunakan bahasa Inggris. Ketuk ikon **Appearance** di samping judul **Today** untuk mengganti tema atau figur anatomi.

## Jalankan di VS Code

1. Ekstrak ZIP lalu buka folder **Reyncana** yang berisi `pubspec.yaml` lewat **File → Open Folder**.
2. Gunakan Flutter SDK 3.50.1, ekstensi **Flutter** untuk VS Code, Node.js 18 atau lebih baru, serta Android SDK. Untuk build ini, pasang platform Android SDK 34 dan 36 di SDK Manager. Cek pemasangan dengan `flutter doctor -v`.
3. Buka terminal VS Code dan jalankan `flutter pub get`.
4. Nyalakan emulator lewat Android Studio Device Manager. Di VS Code pilih emulator itu melalui **Flutter: Select Device**. Pada panel **Run and Debug**, pilih **Reyncana · Emulator Android**, lalu tekan **F5**. VS Code menyalakan REST API lokal di port 8080 dan menjalankan aplikasi.
5. Untuk HP fisik, aktifkan USB debugging, sambungkan kabel dan setujui koneksi. Pastikan `adb devices` menampilkan satu perangkat berstatus `device`. Pilih HP itu di VS Code lalu jalankan **Reyncana · HP lewat USB**. Konfigurasi ini menjalankan `adb reverse` secara otomatis. Pastikan `adb` tersedia di PATH.

REST API menyimpan data di `server/data/reyncana.json`. Kamu bisa mengecek koneksi di laptop lewat `http://127.0.0.1:8080/health`. Jika port 8080 sedang dipakai server yang kamu jalankan manual, tutup terminal server manual itu sebelum menekan F5. Untuk menghentikan server yang dimulai VS Code, gunakan **Tasks: Terminate Task**.

## Menjalankan lewat terminal

Jika memakai emulator Android Studio, jalankan `node server/server.mjs` di terminal pertama. Di terminal kedua, dari folder proyek jalankan:

~~~sh
flutter pub get
flutter run
~~~

Pada HP USB, gunakan dua perintah ini di terminal kedua:

~~~sh
adb reverse tcp:8080 tcp:8080
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8080/api/v1
~~~

## Alur demo UAS

1. Buka **Today → Exercises**, ketuk otot pada figur depan atau belakang, lalu cari gerakan. **+ Plan** menambahkan gerakan ke rencana pada tanggal yang dipilih. **Added** menunjukkan gerakan tersebut sudah masuk. Ketuk nama gerakan untuk membaca instruksi atau melihat ilustrasi.
2. Kembali ke **Today** dan ketuk **Start**. Isikan berat badan atau pilih **Start without logging weight**. Gerakan dalam rencana sudah masuk ke sesi. Tambahkan beban dan repetisi, tandai sedikitnya satu set selesai, lalu ketuk **Save Workout**.
3. Buka **Log**, pilih sesi, ketuk **Edit Workout**, ubah isinya, dan simpan. Pilih **Write a Reflection** untuk menautkan jurnal. Hapus sesi melalui **Delete**. Jurnal tetap dapat dibuka dan tautan ke sesi tersebut dilepaskan.
4. Di **Journal**, pilih tanggal lalu **+ Note** untuk menulis refleksi. **Schedule Workout** tersedia untuk menyusun rencana, termasuk tanggal mendatang. Di **Log → + Log**, Quick Actions juga menyediakan lari, jalan kaki, dan total langkah.
5. Di **Progress**, bandingkan minggu atau bulan, lihat berat badan dan volume tiap otot. Ketuk sel pada kalender aktivitas untuk membuka riwayat tanggal itu. Di **Today → Body Weight**, **Goal** menyimpan target pada perangkat dan **+ Log** memperbarui pengukuran hari yang dipilih.

## Penyimpanan dan REST API

Flutter menyimpan salinan data dan antrean perubahan pada perangkat, terpisah menurut akun dan alamat server. Saat server tersedia, perubahan diteruskan dengan `POST`, `PUT`, atau `DELETE`, lalu aplikasi membaca data melalui `GET`. Tombol status di Today menampilkan jumlah perubahan tertunda, pesan kegagalan, dan **Sync now**. Perubahan yang ditolak server dapat dikoreksi atau dibatalkan dari status sinkronisasi. Pengukuran berat badan disinkronkan. Target berat disimpan pada perangkat.

| Koleksi di bawah `/api/v1` | Isi |
| --- | --- |
| `workout-sessions` | Sesi kekuatan, set, gerakan, repetisi, beban, dan durasi |
| `journal-entries` | Refleksi harian dan tautan ke sesi |
| `calendar-plans` | Rencana per tanggal, jadwal, dan ID gerakan |
| `activities` | Sesi lari dan jalan kaki |
| `daily-step-totals` | Total langkah harian |
| `body-weights` | Satu pengukuran berat badan per tanggal |

Semua koleksi mendukung GET, POST, PUT, dan DELETE. Gunakan `GET /nama-koleksi/:id` untuk detail dan `GET /nama-koleksi?date=YYYY-MM-DD` untuk memfilter tanggal. Saat demo, periksa koleksi dari peramban laptop, misalnya `http://127.0.0.1:8080/api/v1/workout-sessions`.

## Katalog dan bodymap

Data nama, otot, peralatan dan instruksi tersimpan dalam `assets/catalog/exercises.json`. Figur anatomi asli Reyncana untuk pria dan wanita, depan dan belakang, digunakan di katalog, detail gerakan, dan progres. Gambar postur JPG dan animasi GIF dimuat dari sumber media openGym melalui HTTPS. Saat media belum tersedia, aplikasi menampilkan figur anatomi lokal dengan otot sasaran dan instruksi tetap dapat dibaca. Alamat sumber media dapat diatur dengan `--dart-define=EXERCISE_MEDIA_URL=https://host/path` yang menyediakan folder `images` dan `videos`.

## Pemeriksaan proyek

~~~sh
node --test server/server.test.mjs
flutter analyze
flutter test
~~~

Kode model dan konversi JSON ada di `lib/data`, pengelolaan state GetX dan sinkronisasi di `lib/reyncana_controller.dart`, serta formulir dan tampilan di `lib/ui`. Proyek UAS ini dikerjakan secara individu. Lampiran A laporan memuat dokumentasi antarmuka. Lampiran B merangkum lingkup pekerjaan dan alur demonstrasi. PRD, desain, dan arsitektur juga memuat rancangan versi pertama. Ikuti petunjuk di README ini untuk menjalankan versi 2.0.

## Mode akun opsional

Untuk memakai autentikasi Firebase, konfigurasi proyek Firebase dengan Email/Password dan nilai `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_PROJECT_ID` dan `FIREBASE_MESSAGING_SENDER_ID` melalui `--dart-define`, serta `--dart-define=USE_FIREBASE=true`. Instal dependensi server dengan `npm ci` di folder `server`, lalu jalankan server dengan variabel lingkungan `FIREBASE_PROJECT_ID` yang sama. Server memeriksa ID token dan verifikasi email, lalu menyimpan data per akun.

Atribusi ilustrasi anatomi terdapat pada `THIRD_PARTY_NOTICES.md`.
