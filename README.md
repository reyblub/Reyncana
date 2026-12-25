# Reyncana 2.0

**Reyncana** merupakan aplikasi manajemen kebugaran berbasis Flutter untuk perangkat Android yang dirancang untuk membantu pengguna mengelola program latihan, mencatat aktivitas kebugaran, menyusun jurnal, serta memantau perkembangan fisik secara terstruktur.

Aplikasi ini mengusung antarmuka bergaya iOS dengan dominasi tema gelap dan mendukung kustomisasi tampilan melalui pengaturan *Appearance*, termasuk pilihan tema dan figur anatomi.

Reyncana 2.0 menghadirkan sejumlah fitur utama, meliputi:

- **Workout Management:** Pengelolaan jadwal, program latihan, dan pencatatan sesi olahraga.
- **Exercise Catalog:** Katalog berisi 1.324 gerakan latihan beserta informasi otot sasaran, peralatan, dan instruksi pelaksanaan.
- **Workout Journal:** Pencatatan refleksi harian yang dapat dihubungkan dengan sesi latihan.
- **Activity History:** Riwayat latihan, lari, berjalan kaki, dan aktivitas harian.
- **Progress Tracking:** Pemantauan perkembangan aktivitas, volume latihan, serta berat badan.
- **Body Visualization:** Visualisasi anatomi tubuh bagian depan dan belakang untuk membantu identifikasi kelompok otot.

Antarmuka aplikasi menggunakan bahasa Inggris.

---

## 1. Persyaratan Sistem dan Lingkungan Pengembangan

Sebelum menjalankan proyek, pastikan perangkat telah memenuhi persyaratan berikut.

| Komponen | Persyaratan |
|---|---|
| Framework | Flutter SDK 3.50.1 |
| Bahasa Pemrograman | Dart |
| Runtime Backend | Node.js 18 atau lebih baru |
| Platform | Android |
| Android SDK | Platform API 34 dan 36 |
| IDE | Visual Studio Code |
| Ekstensi IDE | Flutter |
| Android Emulator | Android Studio Device Manager |

Pastikan Flutter SDK, Android SDK, dan Android Debug Bridge (ADB) telah terkonfigurasi dengan benar.

Untuk memeriksa lingkungan pengembangan, jalankan:

```sh
flutter doctor -v
```

## 2. Instalasi dan Konfigurasi Proyek

### 2.1 Membuka Proyek

1. Ekstrak arsip ZIP proyek.
2. Buka Visual Studio Code.
3. Pilih **File → Open Folder**.
4. Pilih direktori `Reyncana` yang berisi file `pubspec.yaml`.

Pastikan direktori yang dibuka merupakan root project, bukan subdirektori di dalam proyek.

### 2.2 Instalasi Dependensi

Buka terminal pada direktori utama proyek, kemudian jalankan:

```sh
flutter pub get
```

Perintah tersebut digunakan untuk mengunduh dan mengonfigurasi seluruh dependensi Flutter yang tercantum dalam `pubspec.yaml`.

### 2.3 Konfigurasi Android Emulator

1. Buka Android Studio.
2. Masuk ke **Device Manager**.
3. Jalankan emulator Android yang tersedia.
4. Kembali ke Visual Studio Code.
5. Pilih perangkat melalui **Flutter: Select Device**.
6. Buka panel **Run and Debug**.
7. Pilih konfigurasi **Reyncana · Emulator Android**.
8. Tekan `F5` untuk memulai aplikasi.

Konfigurasi tersebut secara otomatis menjalankan REST API lokal pada port `8080` sekaligus menjalankan aplikasi Flutter.

### 2.4 Konfigurasi Perangkat Android Fisik

Untuk menjalankan aplikasi melalui perangkat Android fisik:

1. Aktifkan **Developer Options** dan **USB Debugging** pada perangkat.
2. Hubungkan perangkat ke komputer menggunakan kabel USB.
3. Setujui permintaan otorisasi debugging.
4. Periksa koneksi perangkat menggunakan:

```sh
adb devices
```

Pastikan perangkat terdeteksi dengan status `device`.

5. Pilih perangkat melalui **Flutter: Select Device**.
6. Pada panel **Run and Debug**, pilih konfigurasi **Reyncana · HP lewat USB**.

Konfigurasi ini menjalankan `adb reverse` secara otomatis untuk meneruskan koneksi port API dari perangkat Android ke komputer. Pastikan ADB telah tersedia melalui PATH sistem.

---

## 3. Menjalankan Aplikasi Melalui Terminal

Selain menggunakan konfigurasi Run and Debug, aplikasi dapat dijalankan secara manual melalui terminal.

### 3.1 Android Emulator

Gunakan dua terminal terpisah.

**Terminal 1 – Menjalankan REST API**

```sh
node server/server.mjs
```

**Terminal 2 – Menjalankan Flutter**

```sh
flutter pub get
flutter run
```

### 3.2 Perangkat Android Fisik melalui USB

Jalankan perintah berikut pada terminal kedua setelah REST API aktif:

```sh
adb reverse tcp:8080 tcp:8080
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8080/api/v1
```

### 3.3 Pemeriksaan REST API

REST API menyediakan endpoint pemeriksaan kesehatan layanan:

```text
http://127.0.0.1:8080/health
```

Data aplikasi disimpan pada:

```text
server/data/reyncana.json
```

**Catatan operasional:**

- Pastikan port `8080` tidak sedang digunakan oleh layanan lain.
- Apabila REST API telah dijalankan secara manual, hentikan proses tersebut sebelum menjalankan konfigurasi F5 yang juga menginisialisasi server.
- Untuk menghentikan server yang dijalankan melalui VS Code, gunakan perintah **Tasks: Terminate Task**.

---

## 4. Panduan Demonstrasi Fitur

Bagian ini menjelaskan alur penggunaan fitur utama aplikasi sebagai panduan pengujian dan demonstrasi.

### 4.1 Exercise Catalog dan Workout Planning

1. Buka halaman **Today → Exercises**.
2. Pilih kelompok otot melalui figur anatomi bagian depan atau belakang.
3. Gunakan fitur pencarian untuk menemukan gerakan latihan.
4. Pilih **+ Plan** untuk menambahkan gerakan ke rencana latihan pada tanggal yang dipilih.
5. Status **Added** menunjukkan bahwa gerakan telah berhasil dimasukkan ke dalam rencana.
6. Ketuk nama gerakan untuk membuka detail, instruksi pelaksanaan, dan ilustrasi.

### 4.2 Memulai dan Menyimpan Sesi Latihan

1. Kembali ke halaman **Today**.
2. Pilih **Start** untuk memulai sesi latihan.
3. Masukkan berat badan atau pilih **Start without logging weight** untuk melanjutkan tanpa mencatat pengukuran.
4. Gerakan yang telah dimasukkan ke dalam rencana otomatis tersedia pada sesi latihan.
5. Masukkan beban dan jumlah repetisi untuk setiap set.
6. Tandai set yang telah diselesaikan.
7. Pilih **Save Workout** untuk menyimpan sesi latihan.

### 4.3 Pengelolaan Riwayat Latihan

Halaman **Log** menyediakan akses ke riwayat sesi latihan yang telah tersimpan.

Fungsionalitas yang tersedia:

- **Edit Workout:** Mengubah informasi dan detail sesi latihan.
- **Write a Reflection:** Menghubungkan sesi latihan dengan entri jurnal.
- **Delete:** Menghapus sesi latihan.

Apabila sesi latihan dihapus, entri jurnal yang terkait tetap dipertahankan. Hubungan antara jurnal dan sesi tersebut akan dilepaskan.

### 4.4 Journal dan Penjadwalan Latihan

Halaman **Journal** digunakan untuk mencatat refleksi dan aktivitas harian.

Fitur yang tersedia:

- Memilih tanggal untuk melihat catatan harian.
- Menggunakan **+ Note** untuk membuat entri jurnal baru.
- Menggunakan **Schedule Workout** untuk menyusun rencana latihan, termasuk jadwal pada tanggal mendatang.

Selain itu, halaman **Log → + Log** menyediakan Quick Actions untuk mencatat aktivitas lari, berjalan kaki, dan total langkah harian.

### 4.5 Progress Tracking dan Body Weight

Halaman **Progress** menyediakan visualisasi perkembangan kebugaran berdasarkan data yang telah dicatat.

Fitur utama meliputi:

- Perbandingan progres berdasarkan periode mingguan dan bulanan.
- Pemantauan perubahan berat badan.
- Visualisasi volume latihan berdasarkan kelompok otot.
- Kalender aktivitas untuk melihat riwayat berdasarkan tanggal.

Setiap sel pada kalender aktivitas dapat dipilih untuk membuka riwayat aktivitas pada tanggal terkait.

Pada halaman **Today → Body Weight**, tersedia dua fungsi utama:

- **Goal:** Menetapkan target berat badan yang disimpan secara lokal pada perangkat.
- **+ Log:** Mencatat atau memperbarui pengukuran berat badan berdasarkan tanggal yang dipilih.

---

## 5. Arsitektur Penyimpanan dan REST API

Reyncana 2.0 menerapkan pendekatan penyimpanan lokal dan sinkronisasi dengan REST API untuk mendukung pengelolaan data aplikasi.

### 5.1 Mekanisme Penyimpanan

Aplikasi Flutter menyimpan salinan data dan antrean perubahan (*pending operations*) secara lokal pada perangkat.

Penyimpanan tersebut dipisahkan berdasarkan akun pengguna dan alamat server yang digunakan.

Ketika REST API tersedia, aplikasi akan meneruskan perubahan data melalui metode HTTP berikut:

| Metode | Fungsi |
|---|---|
| GET | Mengambil data dari server. |
| POST | Membuat data baru. |
| PUT | Memperbarui data yang sudah tersimpan. |
| DELETE | Menghapus data dari server. |

Setelah perubahan berhasil diproses, aplikasi dapat mengambil kembali data dari server untuk memperbarui kondisi penyimpanan lokal.

### 5.2 Sinkronisasi Data

Halaman **Today** menyediakan indikator status sinkronisasi yang menampilkan:

- Jumlah perubahan yang masih menunggu sinkronisasi.
- Informasi kegagalan proses sinkronisasi.
- Opsi **Sync now** untuk menjalankan sinkronisasi secara manual.

Apabila perubahan ditolak oleh server, pengguna dapat melakukan koreksi atau membatalkan perubahan melalui antarmuka status sinkronisasi.

Pengukuran berat badan termasuk dalam data yang disinkronkan dengan server, sedangkan target berat badan disimpan secara lokal pada perangkat.

### 5.3 Struktur Endpoint REST API

Seluruh endpoint utama menggunakan prefix:

```text
/api/v1
```

Berikut merupakan koleksi data yang tersedia:

| Endpoint | Deskripsi |
|---|---|
| `workout-sessions` | Data sesi latihan, set, gerakan, repetisi, beban, dan durasi. |
| `journal-entries` | Data refleksi harian dan hubungan dengan sesi latihan. |
| `calendar-plans` | Rencana latihan berdasarkan tanggal, jadwal, dan ID gerakan. |
| `activities` | Data aktivitas lari dan berjalan kaki. |
| `daily-step-totals` | Rekapitulasi jumlah langkah harian. |
| `body-weights` | Data pengukuran berat badan berdasarkan tanggal. |

Seluruh koleksi mendukung operasi GET, POST, PUT, dan DELETE.

### 5.4 Contoh Penggunaan Endpoint

**Mengambil seluruh data sesi latihan:**

```http
GET /api/v1/workout-sessions
```

**Mengambil detail berdasarkan ID:**

```http
GET /api/v1/workout-sessions/:id
```

**Memfilter data berdasarkan tanggal:**

```http
GET /api/v1/workout-sessions?date=YYYY-MM-DD
```

Endpoint dapat diuji melalui browser atau REST API client.

Contoh pemeriksaan koleksi sesi latihan melalui browser:

```text
http://127.0.0.1:8080/api/v1/workout-sessions
```

---

## 6. Exercise Catalog dan Body Map

### 6.1 Dataset Gerakan Latihan

Data katalog latihan disimpan dalam format JSON pada direktori:

```text
assets/catalog/exercises.json
```

Dataset tersebut mencakup informasi:

- Nama gerakan latihan.
- Kelompok otot yang menjadi target.
- Peralatan yang digunakan.
- Instruksi pelaksanaan gerakan.

Katalog menyediakan total **1.324 gerakan latihan** yang dapat digunakan untuk pencarian, penjadwalan, dan pencatatan sesi latihan.

### 6.2 Visualisasi Anatomi

Reyncana menggunakan ilustrasi anatomi yang dirancang khusus untuk aplikasi, dengan variasi figur pria dan wanita.

Visualisasi tersedia dalam empat tampilan:

- Figur pria bagian depan.
- Figur pria bagian belakang.
- Figur wanita bagian depan.
- Figur wanita bagian belakang.

Ilustrasi anatomi digunakan secara konsisten pada katalog latihan, halaman detail gerakan, dan visualisasi progres kelompok otot.

### 6.3 Integrasi Media Eksternal

Gambar postur latihan berformat JPG dan animasi GIF dimuat dari sumber media openGym melalui koneksi HTTPS.

Apabila media eksternal tidak tersedia, aplikasi menggunakan ilustrasi anatomi lokal sebagai alternatif tampilan. Informasi otot sasaran dan instruksi latihan tetap dapat diakses.

Alamat sumber media dapat dikonfigurasi menggunakan:

```sh
--dart-define=EXERCISE_MEDIA_URL=https://host/path
```

Sumber media yang digunakan harus menyediakan direktori:

```text
images/
videos/
```

---

## 7. Pengujian dan Validasi Proyek

Proyek menyediakan beberapa perintah pengujian untuk memeriksa konsistensi kode, fungsionalitas aplikasi, dan layanan backend.

Jalankan perintah berikut dari direktori utama proyek.

### 7.1 Pengujian REST API

```sh
node --test server/server.test.mjs
```

Digunakan untuk menjalankan pengujian otomatis terhadap layanan REST API.

### 7.2 Analisis Kode Flutter

```sh
flutter analyze
```

Digunakan untuk memeriksa potensi kesalahan, masalah struktur kode, dan rekomendasi analisis statis.

### 7.3 Pengujian Flutter

```sh
flutter test
```

Digunakan untuk menjalankan pengujian otomatis pada bagian aplikasi Flutter yang telah memiliki test.

---

## 8. Struktur Direktori dan Organisasi Kode

Kode sumber Reyncana 2.0 disusun berdasarkan pemisahan tanggung jawab antara pengelolaan data, state management, antarmuka pengguna, dan layanan backend.

Komponen utama:

| Direktori/File | Tanggung Jawab |
|---|---|
| `lib/data/` | Model data dan proses konversi JSON. |
| `lib/reyncana_controller.dart` | Pengelolaan state menggunakan GetX dan mekanisme sinkronisasi data. |
| `lib/ui/` | Komponen antarmuka dan halaman aplikasi. |
| `assets/catalog/exercises.json` | Dataset katalog gerakan latihan. |
| `server/server.mjs` | Implementasi REST API. |
| `server/data/reyncana.json` | Penyimpanan data backend. |
| `server/server.test.mjs` | Pengujian otomatis layanan backend. |

Dokumentasi tambahan proyek meliputi:

- **Lampiran A:** Dokumentasi antarmuka aplikasi.
- **Lampiran B:** Rangkuman lingkup pekerjaan dan alur demonstrasi.
- **PRD:** Product Requirements Document.
- **Design Documentation:** Dokumentasi rancangan antarmuka.
- **Architecture Documentation:** Dokumentasi arsitektur sistem.
- **THIRD_PARTY_NOTICES.md:** Informasi atribusi dan lisensi aset pihak ketiga.

Proyek ini merupakan tugas akhir semester (UAS) yang dikembangkan secara individu.

---

## 9. Konfigurasi Autentikasi Firebase (Opsional)

Reyncana 2.0 menyediakan dukungan autentikasi berbasis Firebase sebagai konfigurasi opsional.

Fitur ini memungkinkan pengelolaan data berdasarkan akun pengguna dengan mekanisme verifikasi identitas melalui Firebase Authentication.

### 9.1 Persiapan Firebase

Buat dan konfigurasi proyek Firebase dengan mengaktifkan metode autentikasi **Email/Password**.

Siapkan nilai konfigurasi berikut:

| Parameter | Keterangan |
|---|---|
| `FIREBASE_API_KEY` | API Key proyek Firebase. |
| `FIREBASE_APP_ID` | Identitas aplikasi Firebase. |
| `FIREBASE_PROJECT_ID` | Identitas proyek Firebase. |
| `FIREBASE_MESSAGING_SENDER_ID` | Sender ID Firebase. |

### 9.2 Konfigurasi Aplikasi Flutter

Aktifkan mode Firebase menggunakan parameter berikut:

```sh
--dart-define=USE_FIREBASE=true
```

Sertakan seluruh nilai konfigurasi Firebase melalui parameter `--dart-define` ketika menjalankan atau membangun aplikasi.

### 9.3 Konfigurasi Backend

Masuk ke direktori server:

```sh
cd server
```

Instal dependensi backend:

```sh
npm ci
```

Jalankan REST API dengan variabel lingkungan `FIREBASE_PROJECT_ID` yang sama dengan konfigurasi proyek Firebase pada aplikasi Flutter.

Pada mode ini, server melakukan validasi ID token dan status verifikasi email sebelum memproses permintaan data. Penyimpanan data juga dipisahkan berdasarkan akun pengguna.

---

## 10. Atribusi dan Lisensi

Ilustrasi anatomi dan aset pihak ketiga yang digunakan dalam proyek ini mengikuti ketentuan atribusi dan lisensi sumber masing-masing.

Informasi mengenai atribusi ilustrasi anatomi dan aset terkait dapat ditemukan pada:

```text
THIRD_PARTY_NOTICES.md
```

Penggunaan dan distribusi aset pihak ketiga harus tetap memperhatikan ketentuan lisensi yang berlaku.

---

**Reyncana 2.0 — Fitness Tracking and Workout Management Application**

Dikembangkan menggunakan Flutter dan Dart dengan dukungan REST API untuk pengelolaan data latihan, jurnal, aktivitas, dan progres kebugaran.
