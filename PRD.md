# Reyncana | Product Requirements Document

## Version 2.0 update

The four main tabs are Today, Log, Progress and Journal. The center Start action opens a workout, with an optional weight prompt. Quick Actions is available from Today and Log. Version 2.0 uses a black canvas, neutral cards, a system-blue default accent and English interface text. The 1,324-exercise catalog supports anatomical filtering and adding movements to a dated plan. The original male and female body geometry is used throughout. Body-weight measurements, a device-local goal, a calendar-year activity view and an offline change queue are supported. The sections below document the original functional baseline. See README for the current demo and setup.


**Versi 1.0 · Spesifikasi implementasi UAS Praktikum Mobile Programming · Android · Bahasa Indonesia**

**Judul proyek UAS**  
Pengembangan Reyncana sebagai Aplikasi Flutter untuk Perencanaan Latihan, Pencatatan Aktivitas, dan Jurnal Harian

**Hasil yang ingin dicapai**  
Seorang pemula dapat memilih bagian tubuh yang ingin dilatih, menemukan gerakan yang sesuai dengan alatnya, mencatat set yang selesai, lalu menemukan kembali sesi tersebut melalui tanggal atau peta otot. Pada hari ia berlari atau berjalan, ia dapat langsung mencatat aktivitas tanpa membuka editor latihan beban. Rencana dan catatan pribadi berbagi kalender dengan akses ke riwayat pada tanggal yang sama.

Dokumen ini menetapkan perilaku produk, kontrak data, serta bukti yang harus dikumpulkan saat pengujian. Urutan elemen layar, interaksi sentuh, dan keputusan visual ada di [desain.md](./desain.md). Angka di bagian contoh adalah data uji fiktif. Target penerimaan merupakan sasaran proyek yang perlu diukur saat build tersedia.

[Lingkup versi UAS](#2-keputusan-lingkup) · [Persyaratan fitur](#4-persyaratan-fungsional-versi-uas) · [Aturan pengisian](#52-aturan-input-yang-berlaku-di-klien-dan-api) · [Contoh hitung Progres](#6-definisi-progres-dan-contoh-hitung) · [Kontrak REST](#72-kontrak-rest-minimum) · [Pengujian dan penilaian](#8-rencana-verifikasi-dan-bukti-penilaian)

## 1. Masalah, pengguna, dan ukuran keberhasilan

| Situasi pengguna | Keputusan yang perlu ia ambil | Cara membuktikan aplikasi membantunya |
|---|---|---|
| Berlatih di rumah dan hanya tahu ingin melatih dada | Memilih gerakan yang dapat dilakukan dengan peralatan hari itu | Dari daftar otot, pilih Dada dan Tanpa alat. Buka Push-up lutut dan tambahkan ke sesi tanpa mengetik ulang nama gerakan. |
| Sedang berlatih, menyelesaikan dua dari tiga set | Mencatat pekerjaan yang benar-benar selesai sambil tetap melihat set yang tertunda | Buka lagi sesi dari Log. Tiga baris set tersimpan, dua tercentang. Peta Progres mengkreditkan dua set ke dada. |
| Berjalan saat makan siang dan membaca total langkah sehari dari perangkat lain | Memilih antara langkah sesi dan total satu hari | Rincian jalan tetap menunjukkan langkah sesi. Ringkasan menggunakan total harian yang diisi pengguna satu kali. Sumber angka dapat dibuka. |
| Memindahkan latihan dari Kamis ke Jumat | Mengubah satu rencana dan melihat jadwal yang baru | Edit tanggal dari kalender. Rencana berpindah, penanda kedua tanggal diperbarui, dan riwayat latihan tetap sesuai dengan aktivitas yang telah dicatat. |

**Uji kegunaan sebelum demo.** Usulan sesi dengan lima pengguna yang belum mencoba Reyncana. Berikan tugas, tanpa memperlihatkan urutan tombol. Target pertama adalah sedikitnya empat orang berhasil menemukan gerakan dada tanpa alat, menyimpan satu sesi, dan membukanya kembali pada tanggal yang disebutkan dalam tiga menit. Target kedua adalah sedikitnya empat orang dapat menjelaskan mengapa langkah sesi 2.300 dan total harian 6.400 menghasilkan angka harian 6.400. Catat jumlah peserta, waktu, titik mereka berhenti, dan teks yang disalahpahami. Laporan memuat hasil yang benar-benar diperoleh.

## 2. Keputusan lingkup

| Cakupan | Keputusan versi UAS | Batas penerimaan |
|---|---|---|
| Platform dan perangkat | Flutter/Dart, Android dahulu. Sasaran demo ialah satu emulator Android dan satu ponsel bila tersedia. | Empat halaman utama berfungsi di ponsel potret. Mode lanskap dan huruf besar tetap memungkinkan pencatatan. |
| Identitas | Akun email dan kata sandi, verifikasi lewat tautan, profil dengan nama dan inisial. | Pengguna terverifikasi hanya dapat membaca dan mengubah catatannya sendiri. |
| Temukan gerakan | Katalog, pencarian nama/alias/otot, peta tubuh dua sisi, daftar otot, filter alat, tiga panduan Push/Pull/Legs. | Ada jalur teks yang setara untuk setiap pilihan pada peta. Pencarian dan filter menjadi fitur tambahan yang didemonstrasikan untuk UAS. |
| Catat dan tinjau | CRUD sesi latihan, lari, jalan kaki, jurnal, rencana. Langkah total harian dapat diisi, dikoreksi, dan dihapus. | Semua perubahan data pengguna melalui REST API dan terbaca lagi setelah aplikasi dibuka ulang. |
| Progres | Sesi latihan, menit tercatat, langkah tercatat, hari aktif beruntun, dan jumlah set selesai per otot utama. | Setiap nilai memiliki satuan, rentang tanggal, serta sumber atau jalan ke catatan yang membentuknya. |
| Tema dan tampilan | Pilihan awal mengikuti sistem. Pengguna dapat menetapkan Terang atau Gelap, memilih 8 palet warna aksen (default hijau lime), serta memilih siluet peta otot Pria/Wanita. | Kedua mode memakai neutral surface ramp berkonsep kontras AA/AAA (diadaptasi dari sistem desain `openGym`). |
| Pengembangan berikutnya | Google Sign-In, Health Connect, langkah dari smartwatch melalui aplikasi pendamping, pengingat rencana push, AI Coach, passkey WebAuthn, pencatatan berat badan, impor CSV Strong/Hevy, serta validasi iOS. | Integrasi langkah baru, pengingat push, dan fitur lanjutan `openGym` di luar R01–R16 ditunda ke rilis berikutnya agar lingkup UAS tetap terfokus. |

Fokus pembeda Reyncana ialah hubungan yang bisa diikuti pengguna dari otot ke gerakan, dari gerakan ke set, dan dari angka Progres ke sesi sumber. Jurnal dapat berdiri sendiri. Seseorang boleh menulis pada hari ia tidak berlatih.

## 3. Struktur produk dan jalur utama

| Tujuan pada template | Label di aplikasi | Tanggung jawab |
|---|---|---|
| Today | Hari ini | Tanggal kalender akun, rencana hari ini, aktivitas terakhir hari tersebut, ringkasan langkah, akses panduan mingguan. |
| Log | Log | Riwayat semua aktivitas, detail dan koreksi data. Katalog serta panduan tersedia dari baris tindakan di atas riwayat. |
| Tombol tengah | +, dibacakan “Tambah” | Pilih Catat latihan, Catat lari, Catat jalan, Tulis jurnal, atau Tambah rencana. Menutup pilihan mengembalikan pengguna ke tempat semula. |
| Progress | Progres | Rentang Minggu/Bulan, grafik per metrik, peta set menurut otot utama, serta rincian sesi sumber. |
| Journal | Jurnal | Kalender, rencana terjadwal/tanpa jam, catatan bebas, dan akses “Lihat aktivitas tanggal ini”. |

**Menemukan latihan.** Hari ini atau Log → Katalog gerakan → pilih otot pada gambar atau daftar → pilih alat → buka detail → Tambah ke latihan. Jika editor sudah memiliki gerakan, pilihan baru kembali ke editor yang sama. Jika pengguna memulai dari katalog mandiri, aplikasi membuka editor baru dengan gerakan itu. Membatalkan pemilihan mengembalikan pencarian, filter, dan posisi gulir.

**Mencatat lalu mengoreksi.** Tombol tambah atau Log → pilih jenis → isi fakta aktivitas → simpan → lihat detail dari respons server. Kembali mengembalikan permukaan asal. Tombol Edit memuat nilai tersimpan. Setelah perubahan tanggal, konfirmasi menampilkan tanggal tujuan dan menyediakan “Lihat tanggal”. Hapus membutuhkan konfirmasi dengan nama dan tanggal objek.

**Merencanakan minggu.** Hari ini atau Log → Panduan mingguan → Push, Pull, atau Legs → pilih hari/tanggal → Jadwalkan → simpan rencana. Dari detail rencana, “Lihat panduan” membuka susunan gerakan. Memilih “Gunakan gerakan” menghasilkan draf latihan dengan set belum dicentang. Menjadwalkan, membuka, atau mengubah rencana tidak menghasilkan set selesai.

**Meninjau tanggal.** Jurnal → pilih tanggal → baca rencana dan jurnal atau buka Log bertanggal → buka detail. Menulis dari tanggal terpilih mengisi tanggal tersebut sejak awal. Pengguna dapat mengubahnya sebelum menyimpan. Kembali dari Log memulihkan bulan dan pilihan tanggal kalender.

## 4. Persyaratan fungsional versi UAS

Setiap ID mengikat kebutuhan ke layar dan pengujian. Kondisi penerimaan dapat diperiksa pada antarmuka biasa.

| ID | Kebutuhan dan aturan | Hasil yang dapat diperiksa |
|---|---|---|
| R01 | Daftar/masuk dengan email valid dan kata sandi. Semua domain email yang diterima penyedia boleh digunakan. Akun baru melihat tujuan email, Kirim ulang, dan Saya sudah verifikasi. Tautan Lupa kata sandi meminta email pemulihan melalui penyedia. | Setelah tautan verifikasi dibuka, periksa kembali status, perbarui token, buka Hari ini. Selama menunggu, pengguna bisa memeriksa alamat dan keluar untuk memakai akun lain. Setelah permintaan pemulihan, layar menjelaskan langkah berikut tanpa mengungkap daftar akun. |
| R02 | Header menyediakan streak, tema, dan profil. Profil menunjukkan nama, email, status verifikasi, inisial, zona kalender dan opsi Keluar. Nama tampilan dapat diedit. | Ganti nama lalu buka ulang. Inisial ikut berubah. Keluar mengakhiri akses dan membersihkan data akun dari memori aplikasi. Tema perangkat tetap tersedia pada layar masuk. |
| R03 | Hari ini memuat rencana pada tanggal akun, ringkasan aktivitas tersimpan, langkah beserta sumber, dan akses ke panduan. | Ketuk jumlah aktivitas untuk melihat Log pada tanggal yang sama. Bagian yang berhasil dimuat tetap bisa dibuka ketika bagian lain gagal. |
| R04 | Katalog mendukung pencarian nama, alias serta nama otot utama. Pilihan otot dan alat mempersempit hasil secara bersamaan. | Dada + Tanpa alat menghasilkan Push-up lutut. Kombinasi yang kosong menampilkan filter aktif dan satu tindakan Hapus filter. |
| R05 | Detail gerakan berisi alat, tingkat, petunjuk singkat, otot utama, dan otot pendukung. Tampak depan/belakang memakai ID otot yang sama dengan daftar. | Ketuk kelompok otot pada salah satu representasi dan periksa pilihan pada representasi lain. Tambah dua kali dari editor memfokuskan gerakan yang sudah ada. |
| R06 | Panduan Push/Pull/Legs dapat dibaca dari Hari ini atau Log. Pengguna memilih tanggal dan menyimpan rencana, atau menyalin gerakan ke editor sesi. | Menjadwalkan Legs untuk Jumat menambah satu rencana Jumat. Menyalin panduan hanya menambah gerakan yang belum ada dalam draf dan mempertahankan set yang telah diisi. |
| R07 | Editor latihan menyimpan nama, tanggal, daftar gerakan berurutan, set, repetisi, beban jika relevan, dan status selesai tiap set. Editor juga menampilkan penunjuk waktu sesi, petunjuk riwayat `"Terakhir kali"` & beban terbaik per gerakan, tombol stepper `-/+`, serta timer jeda mengambang (`-15d`, `+15d`, `Lewati`, durasi konfigurabel di Profil). | Satu sesi harus memiliki set selesai. Baris belum selesai tetap terlihat setelah dibuka lagi. Mengubah jumlah centang mengubah peta Progres. |
| R08 | Lari dan jalan kaki memiliki formulir berbeda. Nilai opsional yang kosong disimpan sebagai null. | Lari 2,4 km dalam 18 menit dapat tersimpan tanpa langkah. Jalan 2.300 langkah dapat tersimpan tanpa durasi maupun jarak. |
| R09 | Log mengurutkan tanggal terbaru dahulu, lalu waktu pembuatan dan ID sebagai pemecah seri. Saring menurut tanggal dan jenis aktivitas. | Edit dan hapus tersedia pada detail. Batalkan dialog hapus mempertahankan catatan. Setelah hapus berhasil, data juga hilang dari ringkasan yang terkait. |
| R10 | Pengguna dapat mengisi satu total langkah manual per tanggal dari ringkasan langkah. Angka sesi tetap dapat ditinjau. | Menyimpan total harian 6.400 saat jalan mencatat 2.300 menghasilkan 6.400. Menghapus total manual mengembalikan hasil ke sumber langkah sesi jika tersedia. |
| R11 | Progres memiliki satu rentang bersama untuk grafik, total, dan peta otot (siluet Pria/Wanita dari geometri MuscleMap). Tiap kelompok otot membuka daftar sesi penyumbang. Progres juga menampilkan ringkasan 2×2 metrik, heatmap aktivitas 52 minggu yang dapat diketuk per hari, serta tooltip interaktif pada grafik tren. | Pindah ke minggu sebelumnya mengubah ketiganya. Sesi tanpa set selesai untuk otot pilihan tidak muncul pada rincian otot itu. |
| R12 | Hari aktif beruntun memakai tanggal aktivitas tersimpan. Header membuka penjelasan dan tanggal aktif terkait. | Dua aktivitas pada hari yang sama memberi satu hari aktif. Menghapus atau memindahkan aktivitas terakhir di suatu hari memicu hitung ulang. |
| R13 | Jurnal mendukung tambah, baca, edit, hapus catatan teks bebas. Judul opsional. | Catatan tanpa judul dapat dibuka dari cuplikan. Memindahkan atau menghapus jurnal terakhir memperbarui penanda jurnal pada tanggal asal. |
| R14 | Rencana mendukung CRUD dengan nama, tanggal, jam mulai/selesai opsional, dan catatan. Kalender membedakan rencana dan jurnal. | Jam selesai memerlukan jam mulai dan harus lebih akhir pada hari yang sama. Rencana tanpa jam masuk bagian Tanpa jam. |
| R15 | Preferensi tema mengikuti sistem saat pertama dipakai. Sakelar header dan pengaturan tema bekerja pada nilai preferensi yang sama. Profil → Tampilan juga menyimpan warna aksen (8 pilihan, default lime), diagram tubuh (Pria/Wanita), dan durasi timer jeda (`60s`–`180s` atau nonaktif) secara lokal per perangkat. | Ganti tema di tengah mengisi, lalu buka keyboard kembali. Teks, angka, centang, tanggal, fokus dan posisi form tetap. Mode eksplisit bertahan setelah buka ulang. |
| R16 | Setiap operasi jarak jauh mempunyai status memuat, berhasil, kosong bila relevan, dan gagal disertai tindakan pemulihan. | Respons gagal simpan mempertahankan isian. Ketukan cepat atau pengiriman ulang setelah waktu tunggu habis tidak membuat dua catatan. |

## 5. Kontrak katalog, formulir, dan kalender

### 5.1 Isi awal katalog dan panduan

Taksonomi rilis pertama menggunakan sepuluh kelompok otot. Setiap gerakan memiliki tepat satu otot utama untuk kebutuhan pengelompokan statistik. Otot pendukung dapat berjumlah nol atau lebih. Pembagian ini membuat penjumlahan dapat diaudit dan pengguna tetap dapat membaca keterlibatan otot lain di detail.

| Otot utama pada katalog | Gerakan awal | Alat yang ditampilkan |
|---|---|---|
| Dada | Push-up lutut | Tanpa alat |
| Bahu | Shoulder press dumbbell | Dumbbell |
| Punggung | Row dengan resistance band, seated cable row | Resistance band untuk gerakan pertama, kabel untuk gerakan kedua |
| Bisep | Biceps curl dumbbell | Dumbbell |
| Trisep | Ekstensi trisep kabel | Kabel |
| Perut | Crunch pendek | Tanpa alat |
| Paha depan | Squat berat badan, leg press | Tanpa alat untuk squat, mesin untuk leg press |
| Paha belakang | Leg curl | Mesin |
| Bokong | Glute bridge | Tanpa alat |
| Betis | Calf raise berdiri | Tanpa alat |

**Aturan pencarian.** Pangkas spasi, abaikan kapitalisasi, dan cocokkan potongan nama, alias, atau label otot utama. Urutkan kecocokan nama persis lebih dahulu, lalu menurut nama tampilan. Pilihan otot merupakan satu ID. Pilihan lingkungan adalah Semua, Tanpa alat, Di rumah, atau Di gym. Tanpa alat memilih daftar alat kosong. Di rumah dan Di gym memakai tag tempat pada gerakan. Keduanya dapat memuat gerakan tanpa alat. Di rumah atau Di gym dapat dipersempit lagi ke satu alat spesifik. Saat pengguna mengganti lingkungan, lepaskan hanya filter alat yang sudah tidak tersedia. Indikator hitung dan daftar memakai hasil kueri yang sama.

**Isi panduan.** Push memuat Push-up lutut dan Shoulder press dumbbell. Pull memuat Row dengan resistance band dan Biceps curl dumbbell. Legs memuat Squat berat badan dan Glute bridge. Tampilkan hari yang dipilih pengguna. Sediakan contoh pengisian Senin untuk Push, Rabu untuk Pull, dan Jumat untuk Legs saat demonstrasi. Daftar gerakan dan tanggal dapat diperiksa sebelum menyimpan. Pengguna sendiri mengisi repetisi, beban dan set yang ia selesaikan.

**Penerbitan konten.** Tiap detail membutuhkan nama Indonesia beserta alias yang dikenal, alat, tingkat kesulitan yang telah ditinjau, dua sampai empat petunjuk tertulis, ID otot, serta asal materi. Tim menulis petunjuk dan menggambar peta sendiri atau memakai aset berizin dengan atribusi yang sesuai. Periksa setiap entri sebelum demo. Pustaka gerakan dapat dipakai untuk memeriksa istilah dan variasi. [ACE Exercise Library](https://www.acefitness.org/resources/everyone/exercise-library/)

### 5.2 Aturan input yang berlaku di klien dan API

| Objek | Wajib | Opsional dan validasi |
|---|---|---|
| Profil | Nama tampilan 1–60 karakter setelah trim. Email mengikuti penyedia. | Kata sandi pendaftaran minimal 8 karakter sebagai kebijakan proyek. Terapkan kebijakan yang sama di penyedia. Simpan kata sandi hanya melalui alur autentikasi penyedia. |
| Sesi latihan | Tanggal hari ini/lampau, nama 1–80 karakter, 1–30 gerakan berbeda, minimal satu set selesai dalam sesi. | Durasi integer 1–1.440 menit bila diisi. Catatan maksimal 1.000 karakter. Gerakan berisi 1–50 baris set dan mempunyai urutan. |
| Set | Set selesai memerlukan repetisi integer 1–999. Centang dengan repetisi kosong mengarahkan fokus ke repetisi. | Set belum selesai boleh menyimpan repetisi kosong atau valid. Beban total eksternal opsional 0–9.999,99 kg, maksimal dua desimal. Untuk gerakan tanpa alat simpan beban null. |
| Lari | Tanggal hari ini/lampau, jarak positif dalam km dengan maksimal tiga desimal, durasi integer 1–1.440 menit. | Langkah integer 1–999.999 atau null. Catatan maksimal 1.000 karakter. |
| Jalan kaki | Tanggal hari ini/lampau, langkah integer 1–999.999. | Jarak positif dan durasi seperti lari bila diketahui. Catatan maksimal 1.000 karakter. |
| Total langkah manual | Satu nilai integer 0–999.999 per akun dan tanggal hari ini/lampau. | Nol merupakan isian sah. Kosong berarti belum mengisi. Menghapus isian memakai tindakan tersendiri. |
| Jurnal | Tanggal hari ini/lampau. Isi 1–5.000 karakter setelah trim. Baris baru di dalam paragraf dipertahankan. | Judul maksimal 80 karakter. Gunakan cuplikan isi pada daftar bila judul kosong. |
| Rencana | Nama 1–80 karakter dan tanggal kalender, termasuk tanggal mendatang. | Jam mulai dan selesai format 24 jam, catatan maksimal 1.000 karakter, kunci panduan bila berasal dari Push/Pull/Legs. Untuk lintas tengah malam buat dua rencana bertanggal. |

Jarak masuk sebagai km di UI dan disimpan sebagai meter bulat. Beban masuk sebagai kg dan disimpan sebagai gram bulat. Editor menerima koma desimal Indonesia dan titik desimal keyboard. Satu nilai hanya boleh memiliki satu pemisah desimal. Tampilkan contoh “2,4” di kolom jarak. Kolom integer menerima digit tanpa pemisah ribuan saat diketik. Format tampilan memakai locale Indonesia, misalnya 2,4 km dan 2.300 langkah. Batasi panjang di klien dan server dengan aturan yang sama. Nilai yang salah menampilkan contoh koreksi di dekat kolom dan tetap bisa diedit.

### 5.3 Tanggal, urutan, dan penanda

- Saat profil dibuat, catat zona kalender IANA dari perangkat, misalnya `Asia/Jakarta`. Simpan tanggal aktivitas, jurnal, dan rencana sebagai `YYYY-MM-DD` dalam kalender akun. Tanggal yang dipilih tetap sama saat perangkat berganti zona. Waktu pembuatan/pembaruan teknis menggunakan UTC. Jam rencana berupa waktu lokal pada tanggal kalender akun.
- Minggu berjalan Senin sampai Minggu. Bulan mengikuti kalender. Pada rentang berjalan, beri keterangan “hingga [tanggal hari ini]”. Hari mendatang belum memiliki nilai. Kalender Jurnal tetap memungkinkan merencanakan hari mendatang.
- Kalender menandai jurnal dan rencana secara independen. Sel dengan keduanya menunjukkan dua jenis penanda. Pada tanggal terpilih, tampilkan rencana berjam menurut jam mulai, lalu rencana tanpa jam, lalu jurnal terbaru menurut waktu pembuatan. Gunakan ID untuk urutan stabil saat terdapat nilai yang sama.
- Jika pengguna memindahkan item, perbarui tanggal lama dan baru, termasuk pergantian bulan. Saat detail disimpan dari konteks kalender, arahkan kalender ke tanggal tujuan. Penghapusan satu jenis item mempertahankan penanda jenis lain yang masih mempunyai isi.

## 6. Definisi Progres dan contoh hitung

| Tampilan | Unit dan perhitungan | Data kosong dan cara memeriksa |
|---|---|---|
| Aktivitas pada Hari ini | Jumlah sesi latihan, lari, dan jalan tersimpan pada tanggal tersebut. | Hasil kueri sukses tanpa aktivitas memberi “0 aktivitas”. Ketuk untuk membuka Log bertanggal. |
| Sesi latihan pada Progres | Hitung ID sesi latihan beban yang berbeda pada rentang terpilih. Satu sesi dengan lima gerakan tetap satu sesi. | Nilai nol sah setelah kueri berhasil. Rincian tanggal membuka Log dengan jenis Latihan. |
| Durasi tercatat | Jumlahkan menit yang terisi pada sesi latihan, lari, dan jalan. Hitung juga jumlah aktivitas yang mempunyai durasi. | Semua durasi kosong menghasilkan “Belum ada durasi”. Jika sebagian terisi, tampilkan cakupan angka, misalnya “4 dari 5 aktivitas memiliki durasi”. |
| Langkah harian | Jika ada total manual pada tanggal itu, pakai nilainya, termasuk nol. Jika belum ada, jumlahkan langkah sesi lari/jalan yang mengisinya. Bila keduanya kosong, nilai harian null. | Tampilkan sumber “Total manual” atau “Dari sesi”. Bila satu sesi tidak mengisi langkah, rincian menyebut hanya sesi dengan isian yang terhitung. |
| Langkah periode | Jumlahkan nilai harian yang tersedia. Sertakan jumlah hari yang memiliki angka. | Hari null tampil sebagai celah. Nol eksplisit tampil sebagai nol. Semua hari null menghasilkan “Belum ada data langkah”. |
| Area terlatih | Untuk setiap set yang dicentang, tambahkan satu ke ID otot utama gerakannya pada tanggal sesi. Abaikan set belum selesai. Kelompok yang tampak di dua sisi tubuh berbagi satu hitungan. | Di detail Push-up lutut, trisep dapat ditandai sebagai pendukung. Dua set gerakan itu mengkreditkan dua ke dada. Ketuk Dada di Progres untuk melihat sesi dan jumlah set penyumbangnya. |
| Hari aktif beruntun | Bentuk himpunan tanggal unik yang mempunyai sesi latihan, lari, atau jalan. Jika hari ini aktif, hitung mundur dari hari ini. Jika hari ini belum aktif, mulai dari kemarin bila aktif. Berhenti pada tanggal pertama yang kosong. | Jurnal, rencana dan isian total langkah harian saja tidak menambah hari aktif. Jika hari ini dan kemarin sama-sama kosong, hasil nol. Streak di header selalu memakai hari ini meski pengguna melihat rentang historis. |

**Data acuan QA.** Gunakan jam uji tetap Kamis, 26 November 2026 pukul 10.00 pada zona kalender Asia/Jakarta untuk klien dan backend. Akun uji mulai tanpa riwayat sebelumnya. Pilih periode 23–29 November 2026.

| Tanggal | Data yang dimasukkan | Kontribusi |
|---|---|---|
| Senin, 23 Nov | Push A, 30 menit, Push-up lutut dengan dua set selesai dan satu set belum selesai | 1 sesi latihan, dada 2 set, 1 hari aktif |
| Selasa, 24 Nov | Lari 2,4 km dalam 18 menit, langkah kosong | 18 menit, 1 hari aktif |
| Rabu, 25 Nov | Jalan 20 menit dengan 2.300 langkah. Isi juga total manual 6.400 langkah dan satu jurnal tanpa judul. | 6.400 langkah hari itu, 1 hari aktif, 1 penanda jurnal |
| Kamis, 26 Nov | Sesi rumah 24 menit, Squat berat badan tiga set selesai. Jalan 900 langkah tanpa durasi. Satu rencana Legs pukul 18.30. | 1 sesi latihan, paha depan 3 set, 900 langkah, 1 hari aktif, 1 penanda rencana |

**Hasil minggu tersebut** berjumlah 5 aktivitas, 2 sesi latihan, 92 menit dari 4 aktivitas, 7.300 langkah pada 2 hari berdata, 5 set selesai dan 4 hari aktif beruntun. Di Hari ini untuk Kamis saja, ada 2 aktivitas, 1 rencana dan 900 langkah dari sesi. Memindahkan rencana ke Jumat mengosongkan agenda Kamis dan mempertahankan angka 2 aktivitas. Menghapus lari hari Selasa pada salinan data uji menghasilkan durasi 74 menit dan streak 2 hari pada Kamis. Menghapus total manual Rabu pada data awal menghasilkan 3.200 langkah untuk minggu itu.

## 7. Arsitektur implementasi dan kepemilikan data

**Keputusan teknis.** Gunakan Flutter/Dart di Android, GetX untuk state utama, REST JSON pada Node.js/Express, SQLite persisten untuk API demo, serta Firebase Authentication dengan email dan kata sandi. Template menyebut API Node.js lokal. Lampiran yang tersedia berupa spesifikasi, ketentuan, dan gambar. Kontrak berikut merupakan rancangan implementasi. Tim dapat memetakan rute ke layanan awal bila kode tersedia, sambil mempertahankan perilaku produk.

| Bagian | Tanggung jawab | Bukti yang perlu tersedia |
|---|---|---|
| Flutter | `lib/main.dart` memulai aplikasi, binding dependensi dan router. Pisahkan fitur akun, katalog, log, progres, dan kalender di `lib/`. | Layar memakai `Row`, `Column`, `Card` saat perlu pengelompokan, `TextFormField`, daftar bergulir, dan navigasi antarlayar. `MainActivity.kt` menjadi host Flutter. `build.gradle.kts` menampung konfigurasi build Android. |
| Controller GetX | `LogController` memegang filter, hasil, dan status muat. `WorkoutEditorController` memegang draf dan status simpan. `ThemeController` hidup selama aplikasi terbuka. | State yang diamati memakai `.obs`. `Obx` membangun ulang bagian terkait. Kaitkan editor dengan rutenya agar pergantian tema mempertahankan draf. `setState()` boleh untuk perilaku visual lokal. |
| Repository/API client | Repository memetakan JSON ke model bertipe. API client menangani bearer token, batas waktu, status HTTP, dan parsing error. | Pembacaan serta mutasi menggunakan `Future`, `async`, dan `await`. Controller menerima hasil atau kegagalan bertipe dan memperbarui UI. |
| Backend dan basis data | API memverifikasi ID token, memeriksa klaim verifikasi email untuk data pribadi, lalu mengambil pemilik dari UID token. Simpan perubahan sesi dan semua anaknya dalam satu transaksi. | Akun B tidak melihat daftar atau detail akun A. Token dan isi jurnal tidak dicatat di log operasional. Database tetap berisi catatan setelah proses API dimulai ulang. |
| Penyegaran | Setelah mutasi berhasil, kirim informasi jenis objek, ID, tanggal lama dan baru ke controller terkait. Muat ulang bagian yang terpengaruh. | Satu edit sesi memperbarui detail, Log, Hari ini dan rentang Progres terkait. Satu edit jurnal/rencana memperbarui penanda serta daftar tanggal terkait. |

Untuk verifikasi, gunakan fungsi pengiriman tautan penyedia. Ketika pengguna kembali, muat ulang profil autentikasi dan minta ID token baru agar perubahan status terbaca oleh API. Gunakan proyek autentikasi uji terpisah atau Authentication Emulator dengan project ID yang sama pada klien dan backend untuk demo lokal. Pada emulator, tautan verifikasi tersedia di terminal pengembang. Untuk rilis yang diakses pengguna, gunakan layanan autentikasi dan koneksi HTTPS yang sesuai dengan lingkungan tersebut. [Firebase Flutter, kelola pengguna](https://firebase.google.com/docs/auth/flutter/manage-users) · [Firebase Admin, verifikasi ID token](https://firebase.google.com/docs/auth/admin/verify-id-tokens) · [Firebase Authentication Emulator](https://firebase.google.com/docs/emulator-suite/connect_auth)

### 7.1 Model domain dan penyimpanan

| Model | Atribut inti | Relasi dan aturan |
|---|---|---|
| `UserProfile` | `uid, displayName, email, emailVerified, calendarTimeZone` | Email/status berasal dari identitas. Zona diinisialisasi sekali. Preferensi tema lokal perangkat. |
| `Exercise` | `id, name, aliases[], primaryMuscleId, secondaryMuscleIds[], equipmentIds[], contexts[], level, cues[], active` | Daftar katalog bersama. Satu ID otot utama dan pasangan region depan/belakang disediakan oleh taksonomi. |
| `WorkoutSession` | `id, localDate, title, durationMin?, note?, exercises[], version` | Milik satu pengguna. Urutan gerakan dan set mengikuti array. Saat gerakan ditambahkan, server menyimpan nama dan ID otot utama sebagai salinan historis. |
| `WorkoutExercise / WorkoutSet` | `exerciseId, nameAtLog, primaryMuscleIdAtLog, sets[]`. Set berisi `done, reps?, loadGrams?`. | Edit atau nonaktifkan katalog kemudian tidak mengubah hitungan lama. Pertahankan salinan gerakan lama ketika sesi diedit. Sesi baru memilih gerakan aktif. |
| `ActivityLog` | `id, kind, localDate, durationMin?, distanceM?, steps?, note?, version` | `kind` adalah `run` atau `walk`. Jenis ditetapkan saat pembuatan. UI Log menggabungkan kedua jenis ini dengan ringkasan WorkoutSession. |
| `JournalEntry` | `id, localDate, title?, body, version` | Banyak catatan pada tanggal yang sama. Hanya pemilik membaca isi lengkap dan cuplikan. |
| `CalendarPlan` | `id, localDate, title, startTime?, endTime?, note?, guideKey?, version` | `guideKey` opsional mengacu ke Push/Pull/Legs. Waktu opsional dalam format `HH:mm`. |
| `DailyStepTotal / StepSummary` | Isian manual `localDate, steps, version`. Ringkasan baca `localDate, value?, source`. | Kunci unik total manual ialah `(uid, localDate)`. Sumber ringkasan `manual_day`, `sessions`, atau `none`. |

Semua entitas pribadi menyimpan pemilik di server dan waktu audit `createdAt, updatedAt`. Kolom opsional yang kosong dinormalisasi menjadi null. Tim menulis metode `fromJson()` pada model Dart untuk membaca data server dan `toJson()` untuk membentuk payload tulis. Pisahkan properti keluaran server dari atribut yang boleh dikirim pada mutasi. Uji konversi dua arah menggunakan ActivityLog lari dengan `distanceM = 2400` dan `steps = null`. Aplikasi harus menampilkan 2,4 km dengan kolom langkah kosong, lalu mengirim kembali nilai yang sama.

### 7.2 Kontrak REST minimum

Basis rute yang diusulkan `/api/v1`. Semua permintaan data memakai akun terverifikasi. Filter tanggal `from` dan `to` bersifat inklusif. Koleksi mengembalikan objek dengan `items` dan `nextCursor` yang dapat bernilai null. Log dan daftar sesi memakai halaman awal 20 item dan urutan stabil. Detail dan hasil mutasi mengembalikan objek langsung. Waktu teknis memakai ISO 8601 UTC.

| Rute | Metode | Konsumen dan perilaku |
|---|---|---|
| `/me` | GET, PUT | GET memberi profil sendiri, atau 404 jika profil belum diinisialisasi. Sesudah autentikasi terverifikasi, klien melakukan PUT pertama dengan nama dan zona akun dari perangkat. PUT berikutnya memperbarui nama dan mempertahankan zona tersimpan. Email/UID mengikuti identitas. |
| `/exercises`, `/exercises/{id}` | GET | Koleksi mendukung `q, muscle, context, equipment, cursor`. Detail memuat petunjuk dan otot utama/pendukung. |
| `/guides` | GET | Ketiga panduan beserta daftar ID gerakan berurutan. Detail panduan membaca item yang dipilih. |
| `/workout-sessions`, `/workout-sessions/{id}` | GET/POST koleksi, GET/PATCH/DELETE detail | CRUD sesi beserta set secara atomik. Daftar menerima `from, to, muscle, cursor`. Filter otot hanya mengembalikan sesi penyumbang dan jumlah `matchedCompletedSets`. |
| `/activities`, `/activities/{id}` | GET/POST koleksi, GET/PATCH/DELETE detail | CRUD jalan dan lari. Filter `from, to, kind, cursor`. |
| `/journal-entries`, `/journal-entries/{id}` | GET/POST koleksi, GET/PATCH/DELETE detail | CRUD catatan bebas. Untuk satu hari kirim `from` dan `to` dengan tanggal identik. |
| `/calendar-plans`, `/calendar-plans/{id}` | GET/POST koleksi, GET/PATCH/DELETE detail | CRUD rencana berjam atau tanpa jam. Gunakan `from, to` untuk tanggal terpilih. |
| `/daily-step-totals/{date}` | GET, PUT, DELETE | Membaca, membuat/mengganti atau menghapus angka manual tunggal pada tanggal bersangkutan. Sumber hasil perhitungan tersedia dari ringkasan hari. |
| `/log` | GET | Riwayat gabungan ringkas. Parameter `date, kind, cursor`, dengan jenis `workout, run, walk`. Respons menunjukkan jenis sehingga UI dapat membuka endpoint detail yang benar. |
| `/day-summary?date=YYYY-MM-DD` | GET | Mengembalikan `activityCount, latestActivity, stepSummary`, dan `streak` beserta tanggal beruntun hingga hari ini. Ambil daftar rencana hari itu melalui `/calendar-plans`. |
| `/calendar?month=YYYY-MM` | GET | Daftar tanggal berisi `localDate, journalCount, planCount`. Hari tanpa isi boleh dihilangkan dari hasil yang berhasil. |
| `/progress?period=week&anchor=YYYY-MM-DD` | GET | `period` menerima `week` atau `month`. Respons berisi rentang, batas hingga hari ini, total, jumlah aktivitas/hari berdata, seri harian, dan set per ID otot. |

Contoh body `POST /workout-sessions` untuk sebagian data acuan. Contoh memakai ID katalog yang stabil.

```json
{
  "localDate": "2026-11-23",
  "title": "Push A",
  "durationMin": 30,
  "note": null,
  "exercises": [
    {
      "exerciseId": "push_up_lutut",
      "sets": [
        {"done": true, "reps": 8, "loadGrams": null},
        {"done": true, "reps": 8, "loadGrams": null},
        {"done": false, "reps": null, "loadGrams": null}
      ]
    }
  ]
}
```

Pada sukses pertama, API mengirim 201 dengan ID, versi 1, waktu audit, dan objek tersimpan termasuk salinan nama/otot. PATCH yang berisi `exercises` mengganti seluruh daftar anak dalam satu transaksi. PATCH yang hanya mengubah `title` mempertahankan semua set. Pada sukses baca/edit gunakan 200, dan hapus sukses memakai 204 tanpa body.

Contoh respons `GET /day-summary?date=2026-11-26` pada data acuan. Jalan 900 langkah dimasukkan setelah Sesi rumah sehingga menjadi aktivitas terbaru hari tersebut.

```json
{
  "localDate": "2026-11-26",
  "activityCount": 2,
  "latestActivity": {"id": "walk_demo_26", "kind": "walk", "steps": 900},
  "stepSummary": {"localDate": "2026-11-26", "value": 900, "source": "sessions"},
  "streak": {
    "asOfDate": "2026-11-26",
    "count": 4,
    "firstDate": "2026-11-23",
    "lastDate": "2026-11-26"
  }
}
```

Jika hari terpilih kosong, `latestActivity` bernilai null dan `activityCount` bernilai 0. Jika sumber langkah juga kosong, `stepSummary.value` bernilai null dan `source` bernilai `none`. Streak memakai hari ini sebagai `asOfDate` pada semua tampilan. Rentang `firstDate` sampai `lastDate` memberi daftar tanggal berurutan yang dapat dibuka. Keduanya null jika hitungan nol.

Contoh respons validasi 422 untuk catatan lari dengan jarak nol. Kunci field stabil agar Flutter dapat memfokuskan kolom yang tepat.

```json
{
  "error": {
    "code": "validation_failed",
    "fields": {"distanceM": "Jarak harus lebih dari 0 km."}
  }
}
```

### 7.3 Konsistensi saat jaringan atau penyimpanan gagal

- **Kirim dua kali.** Tombol simpan terkunci selama permintaan berjalan. Setiap pembuatan melalui POST membawa `Idempotency-Key` unik per upaya logis dan per akun. Server menyimpan kunci dan hasil bersama objek dalam transaksi. Bila respons hilang, editor menyimpan salinan payload yang terkirim dan mengulanginya dengan kunci yang sama. Server mengembalikan objek semula. Kunci yang sudah terpakai dengan isi berbeda menghasilkan 409. Setelah objek terkonfirmasi, kirim koreksi pengguna melalui Edit. Validasi yang ditolak sebelum transaksi membebaskan pengguna mengoreksi isian.
- **Dua editor mengubah objek yang sama.** Respons detail menyertakan `version` dan ETag, misalnya versi 3 dengan `ETag: "3"`. PATCH dan DELETE mengirim kembali `If-Match: "3"`. Server membandingkan versi dalam transaksi yang menulis perubahan. Untuk total langkah baru gunakan `If-None-Match: *`, untuk mengganti/menghapus gunakan `If-Match`. Versi yang sudah berubah menghasilkan 412. Tampilkan “Catatan sudah berubah”, simpan salinan isian di layar, dan beri jalan membandingkan nilai terbaru sebelum mengirim perubahan lagi.
- **Jaringan terputus.** Layar memelihara data terakhir yang berhasil dimuat selama sesi akun dan memberi waktu pembaruan. Draf di editor tetap ada selama proses aplikasi hidup. Setelah timeout POST, gunakan tombol Periksa dan coba lagi dengan kunci yang sama. Setelah timeout PATCH/DELETE, baca detail terbaru untuk mengetahui hasil. Ketika aplikasi dibuka ulang setelah ditutup paksa, muat ulang riwayat sebelum menawarkan pembuatan baru.
- **Status autentikasi.** Untuk 401, coba perbarui token satu kali. Jika tetap gagal, minta masuk kembali. Data/draf di memori dikaitkan dengan UID. Akun berbeda memulai ruang kerja kosong. Untuk 403 verifikasi, tampilkan layar verifikasi. Detail milik orang lain dan ID yang tidak ditemukan sama-sama memberi 404.
- **Kesalahan lain.** Gunakan 422 untuk isian salah. Pada 429 tampilkan waktu coba ulang bila tersedia. Pada gangguan server atau timeout, beri konteks tindakan yang gagal. Server mencatat ID permintaan, jenis operasi dan status untuk diagnosis. Hasil kosong ditampilkan hanya sesudah respons baca yang berhasil.

## 8. Rencana verifikasi dan bukti penilaian

| Uji | Tindakan | Hasil yang harus dibuktikan | Kebutuhan |
|---|---|---|---|
| T01 | Daftar, buka tautan, kembali, edit nama dan buka ulang. Uji pemulihan kata sandi. Keluar dan masuk sebagai pengguna B. | Status verifikasi berubah dan nama tersimpan. Pemilik dapat memakai tautan pemulihan. Data A tidak terlihat di daftar atau detail B. | R01, R02 |
| T02 | Dari Log pilih Dada + Tanpa alat. Uji pilihan teks, peta, pencarian alias, dan hasil kosong. | Hasil dan pilihan sinkron. Hapus filter memulihkan daftar. Kembali dari detail mempertahankan pilihan asal. | R04, R05 |
| T03 | Buat Push A seperti JSON, baca, ubah centang, hapus, lalu buka ulang. | Operasi POST/GET/PATCH/DELETE terjadi pada API. Perubahan terpantul pada Log, ringkasan dan peta. | R03, R07, R09, R11 |
| T04 | Coba lari dengan jarak nol, lalu 2,4 km dan 18 menit. Catat jalan 2.300 langkah tanpa jarak. | Form menunjuk kolom salah. Setelah benar, satuan dan nilai null tetap benar saat dibuka kembali. | R08, R16 |
| T05 | Buat total langkah Rabu 6.400, ubah ke 0, hapus, lalu kosongkan langkah pada hari lain. | Sumber berpindah dari Total manual ke Dari sesi setelah hapus. Nol dan kosong terlihat berbeda di grafik dan rincian. | R10, R11 |
| T06 | Muat data acuan. Ganti minggu/bulan, ketuk Dada dan buka Push A. Hapus aktivitas Selasa. | Keluaran cocok dengan bagian 6. Filter tanggal mengikuti periode. Streak terhitung ulang menjadi 2. | R03, R11, R12 |
| T07 | Tambah jurnal tanpa judul, baca, pindah 30 November ke 1 Desember, lalu hapus. Sisakan rencana pada tanggal lama. | Teks utuh dapat dibuka. Hanya penanda yang relevan berpindah atau hilang pada kedua bulan. | R13, R14 |
| T08 | Jadwalkan Legs, uji jam selesai tanpa mulai dan akhir sebelum mulai. Buat juga rencana tanpa jam. | Penolakan tepat di kolom. Panduan dapat dibuka, rencana terurut, draf hasil salin belum memiliki set selesai. | R06, R14 |
| T09 | Saat form berisi repetisi atau jurnal beberapa baris, ganti tema, putar layar, kembali dari pemilih tanggal. | Nilai dan konteks terjaga. Setelah aplikasi ditutup dan dibuka, preferensi tema tetap terbaca. | R15 |
| T10 | Putus jaringan pada baca dan simpan. Simulasikan respons POST hilang setelah transaksi selesai, lalu coba kembali. | UI membedakan gagal dan kosong. Satu objek saja tersimpan, formulir tetap dapat dipulihkan selama editor hidup. | R09, R16 |
| T11 | Buka satu item di dua klien. Edit dari klien pertama, lalu kirim versi lama dari klien kedua. | Klien kedua mendapat konflik, dapat memeriksa data terbaru dan mempertahankan isian sampai ia memilih tindakan. | R09, R13, R16 |
| T12 | Jalankan alur pilih otot, isi set, baca grafik dan kalender dengan TalkBack, tema terang/gelap, dan ukuran huruf 200%. | Semua tindakan dapat dicapai, satuan terbaca, CTA terlihat di atas keyboard, dan legenda serta daftar tanggal bermakna. | R04, R05, R11, R14, R15 |

**Target teknis yang diukur saat pengujian.** Pada emulator demo, API di jaringan lokal, dan data uji 300 aktivitas, ukur waktu dari membuka Log hingga 20 baris pertama dapat dipakai. Sasaran usulan p95 maksimal 2 detik dari 20 pengulangan dengan layanan sudah berjalan. Ukur pencarian sejak karakter terakhir sampai daftar sesuai, dengan sasaran p95 maksimal 700 ms pada kondisi jaringan yang sama. Catat perangkat, kondisi jaringan, ukuran data, jumlah percobaan dan hasil aktual. Simpan screenshot temuan dan langkah reproduksi untuk setiap kegagalan.

### 8.1 Pemetaan ketentuan UAS

| Ketentuan | Bukti implementasi dan bahan laporan |
|---|---|
| Flutter, UI, dan navigasi minimal tiga halaman | Empat tab tujuan dengan tombol tambah sebagai aksi. Tunjukkan navigasi ke katalog, detail dan form. Ambil screenshot satu alur lengkap untuk BAB II dan III. |
| REST API dan CRUD yang dapat didemonstrasikan | T03 merekam membuat, membaca, memperbarui, menghapus sesi, dan membaca ulang riwayat. T07 menunjukkan pola tersebut pada jurnal lintas tanggal. Cantumkan metode, rute, status, dan perubahan di UI. |
| Model Class dan JSON dua arah | Pilih WorkoutSession atau ActivityLog. Perlihatkan payload, `fromJson()`, model yang digunakan widget dan `toJson()` saat menyimpan koreksi. Gunakan data akun uji. |
| State management GetX | Jelaskan hubungan controller, variabel `.obs`, dan widget `Obx` saat mengubah filter serta status simpan. |
| Asinkron, loading, kegagalan | T10 menunjukkan `Future`, `async`, `await`, feedback memuat, error baca/tulis, percobaan ulang dan hasil akhir. |
| Form dan validasi | T04 atau T08 memperlihatkan satu kesalahan nyata, pesan dekat kolom, koreksi dan penyimpanan berhasil. |
| Minimal satu fitur tambahan | T02 mendemonstrasikan pencarian dan filter otot/alat. Hubungkan hasilnya dengan detail gerakan dan editor. |
| Keluaran pengumpulan | Source Flutter di GitHub, kode API/konfigurasi contoh yang diperlukan untuk demo, laporan, tangkapan layar fitur utama, dan uraian pekerjaan individu. |
| Struktur laporan | Sampul berisi judul, nama penyusun, NIM, dan kelas. BAB I latar belakang, tujuan dan deskripsi. BAB II rancangan layar, fitur, alur dan API. BAB III implementasi. BAB IV hasil uji aktual. BAB V kesimpulan dan saran. Lampiran memuat screenshot dan kontribusi. |

### 8.2 Urutan pengerjaan dan presentasi

| Tahap | Hasil yang bisa dijalankan | Syarat lanjut |
|---|---|---|
| 1. Satu alur lengkap | Akun uji terverifikasi, katalog kecil, create/read satu sesi melalui API, Log sesudah buka ulang. | Nama gerakan, tanggal dan set cocok antara form, JSON, database dan UI. |
| 2. Lengkapi pencatatan | Edit/hapus sesi, lari/jalan, langkah manual, pencarian/filter dan panduan. | Pengujian T02 sampai T05 dapat diulang dengan data uji yang sama. |
| 3. Hubungkan tanggal dan ringkasan | Jurnal/rencana CRUD, marker lintas bulan, perhitungan Progres dan streak. | Data acuan bagian 6 menghasilkan angka yang sama pada semua layar terkait. |
| 4. Siapkan demo | Kedua tema, kegagalan jaringan, aksesibilitas, dokumentasi dan latihan presentasi. | Semua kebutuhan R01–R16 memiliki bukti atau catatan kegagalan dengan status nyata. |

**Pengerjaan individu.** Pengembang menangani antarmuka Flutter, model data, REST API, jurnal, progres, sinkronisasi, pengujian, dan dokumentasi. Lampiran B laporan memetakan setiap bagian ke bukti implementasi.

**Naskah demonstrasi, sasaran 7–9 menit.** Tunjukkan masalah pemula dengan satu contoh gerakan. Masuk dengan akun demo dan tunjukkan status verifikasi. Pilih Dada + Tanpa alat, tampilkan panduan gerakan, buat satu sesi dan jelaskan POST serta model JSON-nya. Buka ulang dari Log, ubah set, dan perlihatkan reaksi GetX pada Progres. Ketuk Dada untuk menelusuri sesi sumber. Hapus sesi contoh dan tunjukkan hasilnya. Pindahkan satu rencana ke tanggal lain, lalu ubah tema saat menulis jurnal. Akhiri dengan hasil pengujian nyata, fitur tambahan yang dipakai, dan uraian pekerjaan individu. Siapkan akun uji dan data contoh terpisah agar percobaan hapus tidak mengganggu bukti yang ingin diperlihatkan.

## 9. Sumber keputusan

- Dokumen *KETENTUAN UAS PRAKTIKUM MOBILE PROGRAMMING.pdf*, bagian A–F, menetapkan bentuk kelompok, syarat teknis, laporan, demo dan tanggung jawab anggota.
- Dokumen *Template_Spesifikasi_Reyncana.docx*, bagian 1–7, menetapkan nama produk, kebutuhan pemula, pola navigasi, pencatatan, opsi integrasi dan referensi layar.
- Gambar *Movo Gym Tracker & Planner.jpg* memperlihatkan dua tampak tubuh, legenda dan pembanding waktu. Reyncana menerjemahkan pola ini menjadi jumlah set pada periode yang dapat ditelusuri.
- Tiga proyek yang disebut dalam template memberi rujukan interaksi untuk pemilihan gerakan, pencatatan set, dan pembukaan catatan melalui kalender. [GymMane](https://github.com/InlitX/GymMane) · [LiftLog](https://github.com/LiamMorrow/LiftLog) · [Moodiary](https://github.com/ZhuJHua/moodiary)
- Sistem visual UI/UX Reyncana (palet neutral surface ramp terang/gelap, 8 aksen warna, bilah bawah kaca dengan tombol aksi tengah, daftar inset-grouped, stepper baris set, timer jeda mengambang, heatmap 12 bulan, serta geometri vektor anatomi pria/wanita dari MuscleMap berlisensi MIT) diadaptasi dari [alexpcosta/opengym](https://github.com/alexpcosta/opengym). Fitur openGym di luar R01–R16 (Passkey/WebAuthn, AI Coach, tracking berat badan, impor Strong/Hevy) tetap di luar lingkup rilis UAS.
- Implementasi state reaktif merujuk dokumentasi paket. [GetX untuk Flutter](https://pub.dev/packages/get)
- Untuk integrasi langkah Android tahap berikutnya, rancang satu nilai efektif per tanggal. Pertahankan total manual yang sengaja dimasukkan pengguna. Pada tanggal lain, gunakan agregat Health Connect bila tersedia, kemudian langkah sesi sebagai cadangan. Catat sumber dan waktu sinkronisasi terakhir. Izin ditolak, perangkat tidak mendukung, atau data wearable belum tersedia harus tetap membuka jalur input manual. [Android Developers, data agregat Health Connect](https://developer.android.com/health-and-fitness/health-connect/aggregate-data)
