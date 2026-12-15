# Reyncana | Spesifikasi desain aplikasi

## Version 2.0 design

The current default uses black (#000000), neutral cards (#1C1C1E and #2C2C2E), a #38383A divider and system blue (#0A84FF). Use the English screen labels and full-height Quick Actions, weight and exercise-detail sheets documented in README. The bottom bar occupies its own safe area. Preserve the original anatomical outlines and front/back touch targets. The detailed design below describes the first release.


**Versi 1.0 · Flutter untuk Android · Bahasa antarmuka Indonesia**  
Kebutuhan produk dan aturan data ada di [PRD.md](./PRD.md).

Saat mencatat latihan, pengguna dapat mengisi repetisi lalu langsung mencentang set pada baris yang sama. Saat meninjau minggu, ia perlu tahu dari mana angka pada peta otot berasal. Editor menyediakan baris input yang stabil. Progres memberi ruang terbesar pada peta dan menautkan setiap kelompok otot ke sesi sumber. Jurnal memberi lebih banyak ruang untuk tulisan, dengan tanggal sebagai penghubung ke Log.

[Ukuran dan tipografi](#21-ukuran-ritme-dan-tipografi) · [Tema terang dan gelap](#22-tema-terang-dan-gelap-dengan-palet-terbuka) · [Spesifikasi layar](#4-spesifikasi-layar-dan-interaksi) · [Peta tubuh dan Progres](#l07-progres-peta-tubuh-dan-grafik) · [Keadaan antarmuka](#5-keadaan-antarmuka-dan-umpan-balik) · [Pemeriksaan desain](#61-pemeriksaan-desain-sebelum-demo)

## 1. Terjemahan referensi menjadi keputusan layar

| Detail yang terlihat pada referensi | Penerapan khusus Reyncana | Cara memeriksa rancangan |
|---|---|---|
| Bilah bawah di template menempatkan aksi tambah di tengah empat tujuan | Urutan tetap **Hari ini · Log · Tambah · Progres · Jurnal**. Mengadopsi bilah bawah kaca buram (`BackdropFilter`) ala `openGym` dengan tombol aksi melingkar terangkat (`52–56 dp`, bayangan aksen) di tengah. Tambah membuka panel aksi *inset-grouped* di atas halaman aktif. | Tutup panel tambah dari Jurnal tanggal 25. Kalender tetap pada tanggal 25. |
| Header contoh menempatkan identitas di kiri dan kontrol pribadi di kanan | Gunakan judul besar bergaya editorial (atau wordmark Reyncana + tanggal aktif) di kiri dan tombol aksi melingkar `36 dp` di kanan untuk streak, tema cepat, serta avatar inisial/profil. | Coba akun bernama panjang. Nama lengkap muncul di Profil, sedangkan header tetap muat. |
| Referensi Movo & `openGym` memperlihatkan dua siluet, legenda, heatmap, dan pilihan periode | Pada Progres, tampilkan kisi metrik 2×2, heatmap aktivitas 52 minggu, **Area terlatih** dengan tampak Depan dan Belakang (geometri anatomi Pria/Wanita dari `openGym` MuscleMap), legenda rentang, daftar bar progres otot, dan cip otot yang belum terlatih. | Ketuk Dada dengan data acuan. Panel menunjukkan Push A, Senin 23 November, 2 set. Kembali memulihkan periode dan posisi gulir. |
| Referensi log & `openGym` menunjukkan set yang dapat dicentang, stepper, dan timer jeda | Angka set, beban total, repetisi (dengan kontrol stepper `-`/`+`), dan centang lingkaran `30 dp` mempunyai kolom tetap. Petunjuk `"Terakhir kali"` dan badge `"Terbaik"` tampil di atas kartu set; timer jeda mengambang (`-15d`, `+15d`, `Lewati`) muncul di bawah saat set dicentang. | Centang set kedua. Input set ketiga tetap di tempat, jumlah selesai berubah dan timer jeda mulai berjalan. |
| Kalender pada brief menggabungkan catatan bebas dan rencana | Pilih tanggal sekali. Di bawahnya tampilkan rencana dengan jam, rencana tanpa jam, lalu jurnal. Satu tautan membuka aktivitas pada tanggal itu. | Pindahkan satu-satunya rencana besok. Penanda rencana pindah, penanda jurnal hari asal tetap terlihat. |

**Identitas.** Gunakan wordmark “Reyncana” dan satu simbol R sederhana yang tetap terbaca di sebelah teks pada ukuran 24 dp. Buat siluet tubuh, ikon aplikasi, dan komposisi layar sebagai aset proyek. Gunakan satu keluarga ikon garis dengan ketebalan seragam. Ikon yang berdiri sendiri mempunyai nama tindakan. Gunakan inisial sebagai avatar awal agar profil bisa dipakai sejak akun dibuat.

## 2. Tata letak dan sistem visual

### 2.1 Ukuran, ritme, dan tipografi

| Elemen | Keputusan awal | Perilaku adaptif |
|---|---|---|
| Kanvas | Rancang layar acuan 390 × 844 dp. Uji juga lebar 320, 360, 412 dan 600 dp. Isi menghormati safe area atas dan bawah. | Ukuran di dokumen adalah patokan. Tinggi konten mengikuti teks dan preferensi sistem. |
| Margin dan jarak | Margin utama 16 dp pada ponsel, 24 dp pada lebar ≥600 dp. Skala 4, 8, 12, 16, 24, 32 dp. Gunakan 8 dp untuk elemen berpasangan, 16 dp antarkontrol, 24 dp antarbagian. | Pada layar lebar, batasi kolom editor sekitar 560 dp agar label dan nilai tetap berdekatan. Dua kolom digunakan untuk informasi yang saling melengkapi. |
| Tipografi | Gunakan Roboto, dengan font sistem sebagai cadangan. Judul halaman 26/32 sp, judul bagian 20/26, isi 16/24, label 14/20, keterangan 12/16. Angka ringkasan 30/36. Angka editor dan satuan memakai angka tabular bila tersedia. | Angka sebelum/sesudah garis miring menunjukkan ukuran/tinggi baris pada skala dasar. Ikuti skala teks sistem. Lebarkan baris ke bawah ketika dua teks panjang bertemu. |
| Permukaan | Gunakan permukaan tersendiri untuk peta yang mempunyai legenda bersama atau panel tindakan. Riwayat, agenda, serta isi jurnal memakai baris dan pembatas ringan. | Pada satu layar, berikan satu judul per kelompok informasi. Satu data yang sama muncul dua kali hanya jika salah satunya diperlukan untuk navigasi atau menjelaskan hitungan. |
| Bentuk dan elevasi | Sudut panel utama 16 dp, isian dan kontrol 12 dp. Pilihan filter dapat berbentuk pil. Elevasi menandai panel yang berada di atas halaman dan bilah saat konten bergulir di bawahnya. | Garis tepi atau perbedaan bidang harus tetap cukup jelas pada dua tema. Pertahankan urutan lapisan saat keyboard muncul. |
| Tindakan | Area sentuh minimal 48 × 48 dp untuk Android. Tombol utama minimal 48 dp tinggi. Tombol tambah tengah dapat memakai bidang 56 dp. Satu tindakan dominan per konteks. | Ikon boleh lebih kecil dari target sentuh. Target yang berdekatan tidak bertumpuk. Di editor, fungsinya diambil alih oleh tombol Simpan. |

**Pemakaian ruang pada ponsel.** Judul dan tanggal menjelaskan layar sebelum ringkasan muncul. Pada Hari ini, agenda terdekat berada di atas ringkasan. Pada Progres, kontrol periode dan peta berada di atas grafik tren. Pada editor, gerakan pertama dan set pertamanya terlihat sebelum pengguna perlu menggulir saat keyboard tertutup pada kanvas acuan. Jika ruang menyempit, pindahkan informasi sekunder ke bawah sambil menjaga urutan baca dan tindakan utama tetap terjangkau.

### 2.2 Tema terang dan gelap — Sistem visual adaptasi `openGym`

Sistem visual mengadopsi 4 prinsip inti `openGym`:
1. **Satu skala tipografi, bobot terkendali**: `700` untuk judul besar/angka ringkasan, `600` untuk subjudul & tombol utama, `500` untuk label/cip, `400` untuk isi, serta `FontFeature.tabularFigures()` pada semua angka.
2. **Neutral surface ramp**: Permukaan kartu dan latar memakai abu-abu netral bertingkat (`#000000 → #0E0E10 → #1C1C1E → #2C2C2E → #3A3A3C` di mode gelap; `#F2F2F7 → #F7F7FA → #FFFFFF → #ECECEF → #E3E3E8` di mode terang). Warna jenuh hanya dipakai untuk aksen dan status.
3. **Hairlines, bukan border tebal**: Pemisah antarbaris menggunakan garis tipis `0.5 dp` yang dimulai setelah kolom ikon agar daftar terbaca sebagai satu kesatuan.
4. **Gerak yang mengakui sentuhan**: Pergantian tab/kontrol tersegmen 140–220 ms `ease-out` (`Cubic(0.32, 0.72, 0, 1)`), respons tekan skala ~`0.975`, tanpa animasi dekoratif berlebihan.

**Palet konkret (Dark default & Light):**

| Peran token | Dark mode | Light mode | Dipakai pada |
|---|---|---|---|
| `canvas` (`bg`) | `#000000` | `#F2F2F7` | Latar halaman utama |
| `surfaceElevated` (`bgEl`) | `#0E0E10` | `#F7F7FA` | Latar bottom sheet & bilah kaca bawah |
| `surface` | `#1C1C1E` | `#FFFFFF` | Kartu dan daftar *inset-grouped* |
| `surfaceRaised` (`surface2`) | `#2C2C2E` | `#ECECEF` | Status tekan, kotak stepper, baris fokus Hari ini |
| `surfaceControl` (`surface3`) | `#3A3A3C` | `#E3E3E8` | Trek kontrol tersegmen & switch mati |
| `textPrimary` (`label`) | `#FFFFFF` | `#000000` | Judul, angka utama, teks isi |
| `textSecondary` (`label2`) | `#EBEBF5` @ 60% | `#3C3C43` @ 60% | Subjudul, satuan, keterangan |
| `textMuted` (`label3`) | `#EBEBF5` @ 32% | `#3C3C43` @ 30% | Placeholder, label hari, ikon nonaktif |
| `outline` / `divider` | `#545458` @ 60% (`0.5 dp`) | `#3C3C43` @ 29% (`0.5 dp`) | Hairline separator antarbaris |
| `error` | `#FF453A` | `#FF3B30` | Pesan kesalahan, aksi hapus |
| `warning` | `#FF9F0A` | `#FF9500` | Ikon streak, status terjadwal ulang, timer aktif |
| `gold` | `#FFD60A` | `#FFCC00` | Sorotan target & badge pencapaian |
| `chartBlue` | `#0A84FF` | `#007AFF` | Grafik metrik progres |
| `action` (default `lime`) | `#30D158` (`onAction`: `#000000`) | `#34C759` (`onAction`: `#000000`) | Tombol utama, hari ini, centang set, tombol `+` |

**Delapan pilihan aksen warna (Profil → Tampilan):** `lime` (default), `sky` (`#0A84FF`/`#007AFF`, `onAction: #FFFFFF`), `orange` (`#FF9F0A`/`#FF9500`, `onAction: #000000`), `violet` (`#BF5AF2`/`#AF52DE`, `onAction: #FFFFFF`), `pink` (`#FF375F`/`#FF2D55`, `onAction: #FFFFFF`), `red` (`#FF453A`/`#FF3B30`, `onAction: #FFFFFF`), `teal` (`#40C8E0`/`#30B0C7`, `onAction: #000000`), `gold` (`#FFD60A`/`#FFCC00`, `onAction: #000000`). Nilai `onAction` dipilih berdasarkan kontras WCAG terukur (hitam di atas hijau/teal/kuning/oranye; putih di atas biru/ungu/merah/pink).

**Token peta otot & heatmap (`ThemeExtension`):**
- `muscleBase` = `alphaBlend(textPrimary @ 11%, surface)`, `muscleSilhouette` = `alphaBlend(textPrimary @ 18%, surface)`
- Skala intensitas 4 tingkat (`l1..l4`) = interpolasi `muscleBase` → `action` sebesar `32%`, `56%`, `78%`, `100%` (`setNone` = `l0`, `setLow` = `l2`, `setHigh` = `l4`).
- `musclePrimary` = `action`, `muscleSecondary` = `action @ 45%`, `muscleIdle` = `muscleBase`, garis pemisah otot = `surface`, garis seleksi = `textPrimary`.
- `chartMark` = `action` / `chartBlue`, `chartGuide` = `outline` @ 34%, `chartSelection` = `textPrimary` + tooltip `surfaceRaised`.

**Pengujian palet.** Tetap pertahankan kontras minimal 4,5:1 untuk teks informasi dan 3:1 untuk kontrol aktif/grafik di kedua tema dan pada seluruh 8 pilihan aksen.

**Perilaku tema & preferensi perangkat.** Awal pemasangan memakai **Ikuti sistem**. Ketuk sakelar header untuk berpindah ke mode eksplisit yang berlawanan dengan tampilan saat itu. Profil → Tampilan menyediakan **Ikuti sistem / Terang / Gelap**, **8 swatch warna aksen**, **Diagram tubuh (Pria / Wanita)**, dan **Timer jeda (Nonaktif / 60s / 90s / 120s / 150s / 180s)**. Simpan seluruh preferensi secara lokal per perangkat via `SharedPreferences` dan baca sebelum merender halaman pertama. Dalam mode sistem, perubahan sistem langsung diterapkan. Simpan controller editor, seleksi teks, focus node dan scroll controller di luar objek tema. [Flutter, ThemeMode](https://api.flutter.dev/flutter/material/MaterialApp/themeMode.html)

## 3. Navigasi, pemulihan konteks, dan transisi

| Titik masuk | Tujuan | Aturan kembali atau selesai |
|---|---|---|
| Aplikasi dibuka | Masuk, tunggu verifikasi, atau Hari ini sesuai sesi | Muat status akun sebelum menampilkan data pribadi. Gunakan indikator singkat saat pemeriksaan berlangsung. |
| Tab utama | Hari ini, Log, Progres, Jurnal | Ingat posisi gulir, filter, bulan dan tanggal terpilih untuk tiap tab selama sesi akun. Ketuk ulang tab aktif untuk kembali ke awal daftar setelah halaman detail ditutup. |
| Tambah | Panel lima tindakan | Tampilkan tanggal acuan pada panel. Gunakan tanggal kalender/Log bila asalnya bertanggal, dan hari ini untuk asal lain. Pada tanggal mendatang, aktifkan Tambah rencana. Empat aksi pencatatan menampilkan alasan “Pilih hari ini atau tanggal sebelumnya untuk mencatat” dan tombol Ubah tanggal. |
| Editor latihan → Tambah gerakan | Katalog dalam mode pilih | Setelah memilih, kembali ke draf yang sama dan fokus ke gerakan tersebut. Tombol kembali tanpa memilih memulihkan draf. |
| Detail aktivitas, jurnal atau rencana | Editor atau konfirmasi hapus | Hasil simpan menampilkan detail baru. Kembali menuju asal. Setelah hapus, fokus berpindah ke item berikut atau ke judul bagian jika daftar menjadi kosong. |
| Detail peta di Progres | Panel sesi penyumbang → detail sesi | Kembali dari detail membuka lagi panel pada otot yang sama. Tutup panel untuk kembali pada rentang dan posisi gulir semula. |
| Editor dengan perubahan | Kembali Android, tombol tutup, atau navigasi keluar | Tawarkan “Lanjut mengisi” dan “Buang perubahan”. Editor bersih dapat ditutup langsung. Tutup keyboard lebih dahulu bila aksi Kembali pertama dilakukan saat keyboard terbuka. |

Diagram ini memperlihatkan percabangan yang paling mudah menimbulkan duplikasi sesi pada implementasi.

```mermaid
flowchart TD
    A["Detail gerakan"] --> B{"Editor asal tersedia?"}
    B -->|Ya| C["Gunakan draf yang terbuka"]
    B -->|Tidak| D["Buat draf latihan"]
    C --> E{"Gerakan sudah ada?"}
    E -->|Ya| F["Fokus ke baris lama"]
    E -->|Tidak| G["Tambahkan satu gerakan"]
    D --> G
    F --> H["Isi dan centang set"]
    G --> H
    H --> I{"Simpan berhasil?"}
    I -->|Ya| J["Buka detail tersimpan"]
    I -->|Tidak| K["Pertahankan draf dan isian"]
    K --> H
```

**Rute Flutter usulan.** Gunakan empat rute akar `/today`, `/log`, `/progress`, `/journal`. Rute `/catalog`, `/exercise/:id`, `/guide/:key`, `/profile` dapat dibuka dari tempat yang relevan. Formulir menerima jenis, tanggal awal, ID bila mode edit, dan konteks kembali. Pisahkan rute UI ini dari URL REST. Gunakan satu editor untuk buat dan ubah per jenis objek, dengan judul dan tindakan simpan yang sesuai.

**Gerak.** Gunakan perubahan penanda tab dan pergantian data pendek sekitar 120–180 ms. Panel dapat bergerak masuk sekitar 200 ms. Ganti isi periode sebagai satu unit setelah data baru siap. Bila pengguna meminta pengurangan gerak, gunakan pergantian langsung. Animasi tidak boleh menghalangi ketukan pada tombol selesai atau membuat posisi baris set berpindah.

## 4. Spesifikasi layar dan interaksi

### L01. Akun, verifikasi, dan profil

- **Masuk dan daftar.** Letakkan wordmark, judul “Masuk” atau “Buat akun”, kolom berlabel permanen, lalu tindakan utama. Gunakan keyboard email dan tombol tampil/sembunyikan kata sandi dengan label yang mengumumkan aksinya. Pendaftaran meminta nama tampilan, email dan kata sandi. Perlihatkan syarat panjang kata sandi sebelum dikirim. Selama permintaan berjalan, ganti label tombol menjadi “Sedang masuk” atau “Membuat akun”.
- **Pemulihan.** Tautan “Lupa kata sandi” membuka form email dengan alamat yang sedang diketik. “Kirim tautan pemulihan” menampilkan pesan “Jika email ini terdaftar, periksa kotak masuk untuk mengatur ulang kata sandi.” Sediakan jalan kembali ke Masuk.
- **Verifikasi.** Judul “Periksa email kamu”. Tampilkan alamat yang dimasukkan, “Saya sudah verifikasi”, “Kirim ulang tautan”, dan “Gunakan akun lain”. Mencoba terlalu cepat mengikuti waktu tunggu penyedia jika tersedia. Bila tautan belum dibuka, tetap di sini dengan pesan “Email ini belum terverifikasi”.
- **Profil.** Urutan dari atas ialah inisial dan nama, email dan status verifikasi yang tertulis, Edit nama, zona kalender, Tampilan, lalu Keluar. Jika pengguna keluar, arahkan kembali ke Masuk. Status perangkat seperti tema langsung terlihat pada baris pengaturan, misalnya “Ikuti sistem”.

### L02. Hari ini

| Urutan baca | Contoh pada Kamis, 26 November 2026 | Tindakan dan keadaan alternatif |
|---|---|---|
| 1. Header | Reyncana, “4 hari”, ikon tema, avatar | Ketuk streak untuk melihat tanggal 23–26 Nov dan aturan hari aktif. Pada header sempit, tampilkan angka ringkas dengan nama aksesibel lengkap. |
| 2. Hari dan agenda | “Hari ini”, “Kamis, 26 November”, lalu “18.30 · Legs” | Rencana berikutnya menjadi baris pertama di antara jadwal yang masih akan datang pada hari itu. “Lihat semua” membuka tanggal di Jurnal dengan seluruh rencana. Jika belum ada, tampilkan “Belum ada rencana hari ini” dan Tambah rencana. |
| 3. Aktivitas hari ini | “2 aktivitas”, diikuti aktivitas terakhir yang tersimpan menurut urutan Log | Membuka Log bertanggal. Bila kosong, satu aksi “Catat aktivitas” membuka panel tambah pada pilihan aktivitas. |
| 4. Langkah | “900 langkah”, “Dari sesi” | Ketuk untuk melihat sumber, daftar sesi dengan langkah, serta “Isi total harian”. Jika kosong, beri tindakan yang sama. |
| 5. Panduan mingguan | Tautan Push, Pull, Legs atau satu baris “Panduan mingguan” saat ruang terbatas | Buka panduan dan pertahankan Hari ini sebagai halaman kembali. |

Utamakan informasi yang berhubungan langsung dengan hari aktif. Jika semua jadwal berjam telah lewat, tampilkan jadwal terakhir beserta jamnya dengan label “Jadwal hari ini”. Waktu yang telah lewat tidak mengubah rencana menjadi aktivitas selesai.

### L03. Panel Tambah dan Log

**Panel Tambah.** Susun Catat latihan, Catat lari, Catat jalan, Tulis jurnal, dan Tambah rencana sebagai lima baris dalam satu kolom. Ikon, label, dan seluruh lebar baris dapat diketuk. Di atas daftar, tampilkan tanggal tujuan, misalnya “Kamis, 26 November”. Panel dapat digulir di layar pendek. Tutup melalui tombol, Kembali, atau ketuk di luar saat belum ada editor. Kembalikan fokus ke tombol tambah asal.

**Log.** Judul diikuti akses “Katalog gerakan” dan “Panduan mingguan”. Di bawahnya tampilkan filter Semua/Latihan/Lari/Jalan serta kontrol tanggal. Kelompokkan riwayat berdasarkan tanggal. Setiap baris memakai judul yang bisa dikenali saat membaca cepat dan satu baris fakta. Contoh “Push A” diikuti “1 gerakan · 2 set selesai · 30 menit”, “Lari” diikuti “2,4 km · 18 menit”, atau “Jalan kaki” diikuti “900 langkah”. Unit kosong dihilangkan. Kontrol “Hapus tanggal” mengembalikan semua tanggal. Jika halaman berikut gagal dimuat, pertahankan baris yang sudah ada dan tampilkan “Coba muat berikutnya” di akhir daftar.

### L04. Katalog, pemilih otot, dan detail gerakan

1. **Temukan.** Mulai dengan kolom “Cari gerakan atau otot”. Berikutnya tampilkan kontrol “Pilih otot”, pilihan lingkungan, alat spesifik bila relevan, lalu jumlah hasil. Ketika pengguna mengetik, tunggu sekitar 250 ms sebelum meminta hasil. Respons lama tidak boleh menggantikan hasil kueri terbaru.
2. **Pilih otot.** Buka panel dengan mode Peta dan Daftar. Pada peta, tulis “Depan” dan “Belakang” langsung di dekat tubuh. Ketuk area untuk memilih satu kelompok. Nama muncul di bawah gambar dan pada tombol “Pilih Dada”, misalnya. Daftar menggunakan label otot yang sama dan indikator pilihan. Menutup sebelum menerapkan memulihkan filter lama.
3. **Baca hasil.** Tiap baris berisi nama gerakan, alat, dan kelompok utama. Contoh “Push-up lutut” dengan “Dada · Tanpa alat”. Balik dari detail memulihkan teks pencarian, lingkungan, alat, dan gulir. Untuk hasil kosong akibat kombinasi filter, tindakan “Hapus filter” mempertahankan kueri teks. Untuk teks yang tidak cocok, tindakan “Hapus pencarian” membersihkan kueri.
4. **Baca detail.** Nama gerakan dan alat di atas, diikuti tingkat kesulitan, peta utama/pendukung beserta nama, lalu 2–4 petunjuk gerakan. Jadikan “Tambah ke latihan” tombol bawah. Saat gerakan sudah ada, tindakan menjadi “Lihat di latihan” dan memfokuskan baris yang ada.
5. **Panduan mingguan.** Tab Push/Pull/Legs membuka daftar gerakan dalam urutan panduan. Ketuk gerakan untuk membaca detail. “Jadwalkan” membuka form rencana dengan nama dan tanggal yang dapat dikoreksi. “Gunakan gerakan” menyalin ke editor. Beri umpan balik jumlah gerakan baru yang masuk bila pengguna sudah punya draf.

### L05. Editor latihan dan detail sesi

| Bagian | Susunan dan perilaku |
|---|---|
| App bar | Kembali, “Catat latihan” atau “Edit latihan”, dan menu Tampilan. Halaman memakai ruang penuh. |
| Identitas sesi | Nama sesi, tanggal, durasi opsional. Beri label “Nama sesi”, contoh “Push A”. Saat dibuka dari katalog, fokus pertama menuju repetisi set awal. Nama yang masih kosong akan diminta ketika menyimpan. |
| Header gerakan | Nama, alat, “2 dari 3 set selesai”, menu Hapus gerakan. Pertahankan nomor set dan urutan gerakan saat validasi gagal. |
| Baris set | Nomor set di kiri, Repetisi, Beban total (kg) bila relevan, centang Selesai. Beban total adalah jumlah beban eksternal yang pengguna catat untuk satu set. Pada gerakan tanpa alat, gunakan ruang kolom beban untuk memperluas kolom repetisi. |
| Aksi editor | “Tambah set” menambahkan baris belum dicentang tepat setelah set terakhir gerakan tersebut. “Tambah gerakan” membuka katalog. Menu baris memungkinkan menghapus set dari draf. Setelah menghapus baris terakhir, pertahankan satu baris kosong atau tawarkan Hapus gerakan. |
| Bagian akhir | Catatan opsional lalu tombol “Simpan latihan” tetap dapat dicapai di atas keyboard. Menyimpan dengan nol set selesai membawa fokus ke daftar set dan memberi pesan “Tandai minimal satu set yang selesai.” |
| Detail tersimpan | Tanggal, nama, durasi bila ada, ringkasan dan seluruh gerakan/set dalam urutan simpan. Bedakan “Selesai” dan “Belum selesai” dengan ikon dan teks. Tindakan Edit di atas, Hapus dalam menu dengan konfirmasi. |

Pada layar sempit atau font besar, pindah dari tabel set ke satu blok per set. Contohnya “Set 2”, kolom Repetisi, kolom Beban total bila relevan, dan centang Selesai. Enter/Berikutnya memindahkan fokus ke kolom yang berlaku. Tombol centang tidak menutup keyboard atau menambah set baru. Perubahan angka pada satu baris mempertahankan kursor pada baris tersebut.

### L06. Lari, jalan kaki, dan total langkah harian

| Layar | Urutan kolom | Hal yang harus terlihat saat selesai |
|---|---|---|
| Catat lari | Tanggal, Jarak (km), Durasi (menit), Langkah (opsional), Catatan (opsional) | Detail “Lari · 2,4 km · 18 menit”. Bila langkah kosong, rincian menulis “Belum diisi” pada tempat yang memang membahas langkah. |
| Catat jalan | Tanggal, Jumlah langkah, Durasi (opsional), Jarak (opsional), Catatan (opsional) | “Jalan kaki · 2.300 langkah”. Pengguna dapat mengisi durasi kemudian melalui Edit. |
| Langkah hari ini | Tanggal dan total yang sedang dipakai, nama sumber, rincian langkah per sesi, lalu “Isi total harian” atau “Ubah total harian” | Sebelum menyimpan 6.400, beri penjelasan “Total ini akan dipakai sebagai angka hari Rabu. Langkah pada sesi tetap tersimpan.” |
| Hapus total manual | Sebut tanggal dan nilai, lalu jelaskan sumber pengganti bila diketahui | Contoh “Hapus total 6.400 langkah? Ringkasan Rabu akan memakai 2.300 langkah dari sesi.” Tombol Batal dan Hapus total. |

Tulis unit pada label di luar area angka agar tetap terlihat saat diketik. Kolom numerik tidak memformat ulang ribuan pada setiap ketukan. Gunakan contoh lokal “2,4” untuk jarak dan “2300” untuk langkah. Saat pengguna menyimpan input salah, pertahankan angka yang ia ketik dan arahkan fokus ke kolom pertama yang perlu diperbaiki.

### L07. Progres, peta tubuh dan grafik

**Komposisi layar acuan pada lebar 390 dp.** Mulai dengan judul **Progres**. Tepat di bawahnya ada kontrol Minggu/Bulan dan navigasi tanggal. Bagian utama adalah panel **Area terlatih**, dengan baris konteks “5 set selesai · 2 sesi”, dua siluet setinggi sekitar 152–184 dp, dan legenda. Setelah peta, tampilkan kelompok dengan set pada periode itu dalam urutan jumlah set menurun, lalu menurut nama pada nilai sama. Letakkan grafik metrik di bawah panel. Bentuk ini memberi pengguna jawaban tentang otot dan angka sumber dalam satu kali gulir pendek.

| Zona | Isi dengan data acuan PRD | Interaksi |
|---|---|---|
| Rentang | Minggu dipilih, “23–29 Nov 2026”, keterangan “Hingga Kamis, 26 Nov” | Sebelumnya membuka minggu lalu dengan satu ketuk. Berikutnya aktif hanya sampai rentang saat ini. Beralih ke Bulan mempertahankan tanggal acuan. Jika sedang melihat masa lalu, tampilkan Kembali ke periode ini. |
| Peta | Dua tampak yang diberi label. Dada berada pada rentang 1–2 set, paha depan pada 3+ set. | Ketuk bidang atau baris bernama. Tampilkan “Dada · 2 set selesai”, diikuti “Push A · 23 Nov · 2 set”. Buka sesi → kembali ke panel yang sama. |
| Legenda dan daftar | “0 set”, “1–2 set”, “3+ set”. Baris teratas “Paha depan · 3 set”, kemudian “Dada · 2 set”. | Tindakan “Lihat semua otot” juga menampilkan kelompok dengan nol. Kelompok tanpa kontribusi menjelaskan bahwa belum ada set pada rentang itu. |
| Metrik | Pemilih “Sesi latihan”, “Durasi”, “Langkah”. Awal membuka Sesi latihan. Angka ringkasan masing-masing ialah 2 sesi, 92 menit, dan 7.300 langkah. | Saat Durasi dipilih, sertakan “4 dari 5 aktivitas memiliki durasi”. Untuk Langkah tulis “2 hari memiliki data”. Pemilihan metrik mengubah angka dan grafik pada bagian metrik saja. |
| Rincian grafik | Batang atau daftar nilai per tanggal, dilengkapi angka, unit dan periode | Ketuk nilai atau pilih “Lihat data” untuk membuka rincian yang setara. Sesi/durasi membuka kontribusi aktivitas. Langkah membuka total dan sumber pada hari itu. |

**Geometri peta.** Gunakan satu aset vektor asli dengan sistem koordinat yang konsisten untuk masing-masing sisi. Petakan setiap wilayah gambar ke ID kelompok otot. Area simetris kiri/kanan berbagi ID. Saat salah satunya dipilih, tampilkan kedua sisi yang relevan dan fokuskan satu baris nama. Katalog menampilkan satu pilihan. Detail gerakan membedakan utama/pendukung. Progres memakai intensitas jumlah set. Masing-masing konteks mempunyai legenda sendiri.

| Konteks peta | Aksi ketuk | Yang terbaca sebagai teks |
|---|---|---|
| Pemilih otot di katalog | Pilih kelompok dan terapkan filter | “Dada, dipilih”, tombol “Pilih Dada” dan jumlah hasil setelah diterapkan |
| Detail gerakan | Baca peran otot pada gerakan terpilih | Untuk contoh Push-up lutut, kelompokkan Dada di bawah label Utama serta Trisep dan Bahu di bawah Pendukung. Gunakan atribut katalog setelah peninjauan konten. |
| Area terlatih di Progres | Lihat kontribusi dalam periode | “Dada, 2 set selesai, 1 sesi, buka rincian”. Sisi depan dan belakang tidak membacakan dua kali hitungan yang sama. |

**Ukuran sempit.** Pertahankan rasio siluet. Jika lebar bagian dalam kurang dari 300 dp atau nama/legenda akan terpotong, tampilkan satu tubuh dengan kontrol **Depan / Belakang**. Baris nama tersedia tepat setelah gambar. Area kecil atau bertumpuk dapat dipilih lewat daftar berukuran sentuh penuh. Satu kelompok otot bisa mempunyai beberapa region gambar. Gunakan satu item semantik untuk satu pilihan kelompok.

**Pemetaan aset ke data.** Tabel berikut menetapkan bidang interaktif pada ilustrasi yang disederhanakan. Ilustrator dapat membagi bidang menjadi beberapa path dengan ID kelompok yang sama. Sisi tubuh dilihat dari sudut pandang figur. Pilihan berlaku untuk kelompok kiri dan kanan sekaligus.

| ID katalog/API | Label | Bidang yang dapat diketuk pada ilustrasi |
|---|---|---|
| `chest` | Dada | Depan, dua bidang dada |
| `shoulders` | Bahu | Depan dan belakang, tudung bahu kiri/kanan |
| `back` | Punggung | Belakang, bidang punggung di bawah bahu dan di atas panggul |
| `biceps` | Bisep | Depan, lengan atas kiri/kanan |
| `triceps` | Trisep | Belakang, lengan atas kiri/kanan |
| `abs` | Perut | Depan, bidang perut tengah |
| `quads` | Paha depan | Depan, paha kiri/kanan |
| `hamstrings` | Paha belakang | Belakang, paha kiri/kanan |
| `glutes` | Bokong | Belakang, kedua bidang bokong |
| `calves` | Betis | Belakang, tungkai bagian bawah kiri/kanan |

**Grafik.** Mode Minggu menggunakan tujuh tanggal. Mode Bulan mengelompokkan tampilan ke tanggal 1–7, 8–14, 15–21, 22–28, dan 29–akhir bulan bila ada. Kelompok terakhir mengikuti panjang bulan yang sebenarnya. Ketuk kelompok untuk membuka rincian per tanggal. Jumlah per kelompok menggunakan aturan data tersedia pada PRD. Sumbu dimulai dari nol untuk metrik hitung, unit terlihat di dekat nilai, dan ujung atas mengikuti data aktual. Nol eksplisit memiliki indikator di garis dasar. Data yang belum diisi memakai celah dengan label “Belum ada data” di daftar. Hari mendatang tidak diberi titik. Dalam periode berjalan yang seluruhnya kosong, tampilkan “Belum ada aktivitas pada periode ini” dan tindakan Catat aktivitas. Pada periode historis kosong, tampilkan Pilih periode. Jika hanya ada lari/jalan, kosongkan panel otot dengan “Belum ada set latihan pada periode ini” dan tetap tampilkan metrik yang tersedia.

### L08. Jurnal, kalender, dan agenda tanggal

| Bagian | Perilaku |
|---|---|
| Header bulan | Bulan dan tahun lengkap, tombol Bulan sebelumnya/Bulan berikutnya, dan Kembali ke hari ini saat tanggal lain dipilih. Ucapkan bulan baru sekali setelah perpindahan. |
| Kalender | Kolom Senin sampai Minggu. Bedakan hari ini dengan garis keliling dan tanggal terpilih dengan bidang terisi serta status semantik. Saat keduanya sama, pertahankan kedua arti dalam pengumuman. |
| Penanda | Gunakan satu titik untuk jurnal dan satu garis pendek untuk rencana, dengan legenda bernama. Bila ada keduanya, kedua bentuk dapat dibaca. Detail aksesibel misalnya “Rabu, 25 November 2026, 1 jurnal, tidak ada rencana”. |
| Agenda terpilih | Judul tanggal lengkap. Rencana berjam tampil sebagai kolom waktu dan nama. Bagian Tanpa jam hanya muncul bila berisi. Jurnal menampilkan judul atau cuplikan, paling banyak dua baris, dan membuka teks utuh saat diketuk. |
| Tindakan kontekstual | Tulis jurnal, Tambah rencana, serta Lihat aktivitas tanggal ini. Tombol dari tanggal mendatang menjelaskan aturan tanggal jurnal dan memprioritaskan Tambah rencana. |
| Pergantian bulan | Pertahankan angka hari jika ada, dan pilih hari terakhir bila lebih pendek. Contoh 31 Januari ke Februari 2026 memilih 28 Februari. Sesudah edit lintas bulan, buka tanggal tujuan item dan muat ulang kedua bulan. |

Jika lebar area kalender tidak cukup untuk tujuh target masing-masing 48 dp, bentangkan kalender ke area aman yang tersedia. Jika masih kurang dari 336 dp atau angka menjadi berdesakan pada skala teks besar, gunakan tampilan **Daftar tanggal**. Sediakan pemilih bulan dan daftar semua tanggal pada bulan tersebut. Tiap baris menyebut tanggal, jumlah jurnal dan rencana. Pemilihan tanggal menghasilkan agenda dan tindakan yang sama dengan grid. Sediakan juga akses manual ke Daftar tanggal dari menu kalender.

### L09. Editor jurnal dan rencana

**Jurnal.** Di atas area tulisan tampilkan tanggal dan kolom “Judul (opsional)”. Beri ruang terbesar untuk kolom “Isi jurnal” dengan keyboard multiline dan posisi kursor yang terjaga. Tampilkan penghitung ketika tersisa 250 karakter dari batas 5.000. Saat isi hanya spasi, tulis “Isi jurnal masih kosong.” Setelah tersimpan, tampilkan teks lengkap dengan pemisah paragraf. Kalender dapat menampilkan cuplikan seperti “Hari ini saya berjalan saat istirahat siang.”

**Rencana.** Tampilkan Nama kegiatan dan Tanggal terlebih dahulu. Opsi “Tambahkan jam” membuka Jam mulai dan Jam selesai (opsional). Pada mode tanpa jam, kedua nilai waktu dikirim sebagai null. Bila pengguna mematikan pilihan jam saat mengedit, tunjukkan perubahan itu sebelum simpan. Jika jam selesai lebih awal atau sama dengan jam mulai, pertahankan isian dan tulis “Pilih jam selesai setelah jam mulai.” Rencana dari panduan menampilkan tautan ringkas kembali ke panduan yang dipilih. Gunakan “Simpan rencana” saat membuat dan “Simpan perubahan” saat mengedit.

**Mengubah tanggal.** Tampilkan pola “Dipindahkan ke Jumat, 27 November” pada hasil simpan. Jika asalnya kalender, kembali menampilkan tanggal tujuan. Pada penghapusan, dialog menyebut “Hapus rencana Legs untuk Kamis, 26 November?” atau “Hapus catatan 25 November?” untuk jurnal tanpa judul. Batal menutup dialog dan mengembalikan fokus ke pemicu.

## 5. Keadaan antarmuka dan umpan balik

| Keadaan | Tampilan | Apa yang terjadi pada data dan fokus |
|---|---|---|
| Membaca pertama kali | Placeholder mengikuti bentuk konten atau indikator berlabel “Memuat riwayat”. Umumkan satu kali. | Struktur halaman dan navigasi tersedia. Tunda angka total sampai pembacaan selesai. |
| Memuat ulang | Pertahankan isi sebelumnya bersama penanda penyegaran. Saat berganti periode, pertahankan label periode lama pada data lama sampai paket baru tiba. | Kueri membawa kunci rentang, akun dan filter. Buang respons yang sudah kedaluwarsa untuk tampilan aktif. |
| Berhasil dengan hasil kosong | Pesan menyebut objek dan rentang, misalnya “Belum ada rencana untuk Jumat, 27 November”. Berikan satu aksi yang masuk akal. | Form baru mewarisi tanggal itu. Filter kosong mempunyai aksi pemulihan filter. |
| Gagal membaca tanpa hasil sebelumnya | “Riwayat belum bisa dimuat.” dan Coba lagi. Bila panel lain berhasil, letakkan pesan pada panel yang gagal. | Coba lagi memakai kueri yang sama dan mempertahankan tanggal/filter. |
| Gagal menyegarkan dengan hasil sebelumnya | “Menampilkan data terakhir, diperbarui 10.14.” dan Coba lagi. | Data terakhir tetap dilabeli dengan sumber waktu. Kontrol simpan menunjukkan hasil permintaannya sendiri. |
| Validasi atau ditolak API | Pesan di bawah kolom terkait serta fokus pada kesalahan pertama. | Pertahankan isian lain dan posisi kursor. Untuk kesalahan set, gulir hingga gerakan dan nomor set terlihat. |
| Menyimpan | Tombol menampilkan “Menyimpan…” dan menahan ketukan berikutnya. | Setelah berhasil, tampilkan objek dengan ID dari server. Bila respons hilang, tampilkan “Penyimpanan belum terkonfirmasi” dan Periksa dan coba lagi. |
| Versi catatan berubah | “Catatan ini sudah diubah.” Sediakan Lihat versi terbaru dan pilihan menyalin kembali perubahan. | Panel menampilkan nilai terbaru berdampingan atau bertumpuk dengan isian pengguna, lalu pengguna memilih melanjutkan edit pada versi baru atau kembali ke detail. |
| Data dihapus saat dilihat | “Catatan ini sudah tidak tersedia.” dan Kembali ke daftar. | Muat ulang daftar asal. Jika tindakan pengguna sebelumnya menghapus dan respons hilang, cek keberadaan item sebelum menampilkan status akhir. |
| Sesi masuk berakhir | “Masuk lagi untuk melanjutkan.” | Selama proses masih hidup, draf dapat dilanjutkan setelah masuk kembali dengan UID yang sama. Keluar eksplisit atau masuk ke akun berbeda membersihkan isi sebelumnya. |

**Teks tindakan.** Gunakan “Simpan latihan”, “Simpan rencana”, “Hapus total”, atau “Pilih Dada” jika objeknya belum jelas dari posisi tombol. Gunakan “Coba lagi” untuk pembacaan gagal. Istilah **sesi latihan** merujuk latihan dengan gerakan dan set. **Aktivitas** merangkum sesi latihan, lari, dan jalan. **Rencana** berarti sesuatu yang dijadwalkan. **Jurnal** menyimpan tulisan. Gunakan perbedaan istilah ini pada judul, tombol, pembaca layar, dan pesan sukses.

## 6. Komponen Flutter, aksesibilitas, dan handoff

| Bagian yang dimiliki komponen | Masukan dan keluaran minimum | Bukti saat ditinjau |
|---|---|---|
| Shell navigasi | Tab aktif, status akun, preferensi tema, ringkasan streak, aksi Tambah | Membuka panel tidak menyeleksi tab kelima. Editor tetap tersedia setelah pergantian tema. |
| Pemilih rentang | Periodisitas, tanggal acuan, tanggal hari ini, aksi sebelumnya/berikutnya | Grafik, peta dan teks periode menampilkan satu rentang yang sama. |
| Peta otot | Mode pemilih/detail/progres, daftar ID otot, peran atau jumlah set, ID terpilih, aksi pilih | Menggambar peta dan daftar dari data yang sama. Nilai kosong, nol, rendah, dan tinggi memiliki representasi yang cocok. |
| Baris set | ID lokal stabil untuk baris draf, nomor tampil, repetisi, beban, centang, kesalahan per kolom | Menghapus set pertama mengubah nomor tampil. Kursor serta isian set lain tetap terikat pada baris yang tepat. |
| Ringkasan langkah | Tanggal, angka nullable, sumber, jumlah sesi berisi langkah, tindakan edit | Nilai 0 dapat diucapkan sebagai “0 langkah, total manual”. Nilai null terbaca sebagai “Belum ada data langkah”. |
| Kalender dan agenda | Bulan, tanggal terpilih, penanda per jenis, state muat masing-masing, aksi buka/tambah | Menghapus jurnal pada tanggal dengan rencana mempertahankan penanda rencana. Mode daftar memakai sumber data yang sama. |
| Form dan tombol simpan | Nilai draf, status kotor/bersih, kesalahan field, status pengiriman, callback hasil | Keluar dari form kotor menawarkan keputusan. Kegagalan simpan tidak menghapus input. |

**Aksesibilitas pada perangkat.** Gunakan label `Semantics` untuk grafik, ikon, dan penanda. Beri urutan fokus konsisten dengan urutan visual. Setelah panel terbuka, arahkan fokus ke judul. Sesudah panel tertutup, pulihkan fokus ke pemicu. Saat grafik atau filter berubah, umumkan hasil singkat, misalnya “1 gerakan ditemukan”. Untuk peta atau kalender, sediakan daftar teks dengan tindakan yang sama. Uji kontrol Android pada target 48 × 48 dp dan uji layout dengan skala huruf sistem yang diperbesar. [Flutter, panduan aksesibilitas visual dan target sentuh](https://docs.flutter.dev/ui/accessibility/ui-design-and-styling)

**Navigasi pada ruang terbatas.** Pada ukuran biasa, keempat label tujuan selalu terlihat di bawah ikon. Jika skala teks membuat lima posisi tidak muat sekalipun label dibungkus, tampilkan tombol “Halaman” dengan nama tujuan aktif dan tombol “Tambah”. Tombol Halaman membuka empat tujuan berlabel lengkap. Pada lanskap pendek, panel tambah, editor, dan kalender dapat digulir. Tambahkan inset keyboard pada bagian bawah form agar kesalahan terakhir dan tombol Simpan bisa dicapai.

**Jalur implementasi.** Gunakan `ThemeData` untuk kedua mode dan `ThemeExtension` untuk token peta/grafik. Komponen menerima peran semantik dari tema. Controller fitur memegang data dan draf. Penyimpanan akun, pemuatan REST, dan perhitungan statistik mengikuti [PRD.md](./PRD.md). Pasang indikator reaktif pada komponen yang berubah. Mengedit repetisi tidak perlu menggambar ulang seluruh shell atau memuat ulang katalog.

### 6.1 Pemeriksaan desain sebelum demo

| Pemeriksaan | Cara menjalankan | Lulus jika |
|---|---|---|
| Peta mudah ditelusuri | Dengan contoh Kamis di PRD, minta penguji menjelaskan angka 2 pada Dada. | Ia dapat membuka Push A, menunjuk dua set tercatat, dan kembali ke periode yang sama. |
| Perbedaan data kosong dan nol | Set total harian ke 0 pada satu hari dan biarkan hari lain tanpa data. Periksa grafik, detail, serta pembaca layar. | Hari pertama dibaca “0 langkah”. Hari kedua dibaca “Belum ada data”. |
| Keterbacaan tema dan simbol | Periksa peta, grafik, jurnal, kalender, editor dengan kesalahan, serta panel hapus dalam dua mode. | Teks memenuhi target kontras, penanda dapat dibedakan lewat bentuk, dan status fokus terbaca. |
| Pengisian satu tangan | Isi set dengan keyboard numerik pada 360 dp, lalu simulasi simpan gagal. | Nomor set, field bermasalah, pesan, dan tindakan koreksi dapat dicapai tanpa kehilangan angka yang sudah benar. |
| Layar kecil dan teks besar | Pada 320 dp dan 200%, pilih satu otot lewat daftar dan satu tanggal akhir bulan, lalu simpan rencana. | Seluruh tujuan, input dan tindakan dapat dijangkau. Daftar tanggal menggantikan grid yang tidak muat. |
| Ketahanan konteks | Dari Jurnal buka Log bertanggal, buka sesi, ganti tema, lalu kembali dua kali. Saat mengedit jurnal, ganti tema lagi. | Tanggal, filter, isi, fokus dan gulir kembali sesuai konteks. Preferensi tetap setelah mulai ulang. |
| Kepadatan isi | Tinjau setiap elemen pada viewport pertama Hari ini dan Progres dengan data acuan. | Judul, nilai, satuan dan tindakan dapat dijelaskan fungsinya. Prioritaskan ruang untuk agenda atau peta bila teks dekoratif mengambil tempat. |

**Paket handoff untuk tim implementasi.** Siapkan frame Hari ini, Log, editor latihan, Progres, dan kalender dengan data acuan yang sama. Tambahkan varian kosong, gagal baca, gagal simpan, dan huruf besar pada layar yang relevan. Untuk keputusan palet, gunakan dua frame Progres identik pada mode terang dan gelap agar perbedaan keterbacaan mudah dinilai. Sertakan ID kelompok pada aset peta, urutan baca, label tindakan, dan pasangan token yang telah diuji. Simpan bukti hasil build pada BAB IV dan lampiran UAS.
