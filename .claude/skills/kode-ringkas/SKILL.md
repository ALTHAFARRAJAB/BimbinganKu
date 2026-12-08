---
name: kode-ringkas
description: Alur kerja tiket Jira, baca desain Figma pengguna lebih dulu, tinjauan UI/UX (ui-ux-pro-max), lalu kode, tinjauan kode (code-review) dan cek keamanan (threat-model), dengan specialist kondisional (grilling, domain-modeling, codebase-design, research, tdd, diagnosing-bugs), pedoman karpathy-guidelines, ponytail (full), dan gaya jawaban caveman. Pakai saat mengerjakan tiket (SCRUM-xxx), menulis, memperbaiki, merefaktor, atau meninjau kode.
---

# Kode Ringkas

Alur kerja plus tiga pedoman: Karpathy (cara berpikir), Ponytail (ukuran hasil), dan Caveman (gaya jawaban). Aturan proyek di `CLAUDE.md` (ID kebutuhan, SDD, keamanan, tes lebih dulu) selalu menang atas berkas ini.

## 0. Alur kerja tiket

Jalankan langkah yang relevan. Lewati yang tidak berlaku (tanpa tiket, tanpa desain, atau tugas kecil) dan sebutkan satu baris apa yang dilewati.

1. **Baca tiket Jira** lewat Atlassian MCP (`getJiraIssue`). Catat kebutuhan, kriteria penerimaan, ID kebutuhan (WP, SEC, AB, NF, AC, KS), dan batasan. Tiket tanpa ID kebutuhan: tambahkan ID ke PRD dulu sebelum kode.
2. **Baca hasil desain pengguna lebih dulu, sebelum menulis rencana atau kode.** Untuk pekerjaan yang menyentuh tampilan:
   - Cari frame lewat link di tiket (deskripsi, komentar, remote link). Ambil `fileKey` dan `node-id` dari URL (`-` jadi `:` pada node-id).
   - Tanpa link, cari di `docs/figma_handoff_kasir.md` bagian 2.2 (peta `KS-UI` ke frame `K-`, `KP-`, `O-`, `OP-`) dan dokumen layar di `docs/design_system_kasir.md`. Halaman acuan koding adalah `Desain Arthur (prototype awal)`; halaman `… 2` adalah salinan lama.
   - Baca frame langsung dari file Figma yang sedang dibuka lewat Desktop Bridge (`figma_execute` hanya membaca, `figma_take_screenshot`), atau Figma resmi (`get_design_context`). Ambil tangkapan layar tiap keadaan (default, kosong, memuat, galat, offline) dan teks aslinya.
   - Catat layout, komponen, teks, status, dan token yang dipakai. Jangan mengubah file Figma tim kecuali pengguna meminta.
   - Frame yang tidak ditemukan atau link yang tidak bisa dibuka: tanya pengguna; jangan menebak frame dan jangan mengarang tampilan.
3. **Satukan dan cocokkan.** Bandingkan tiket, desain, PRD, dan design system. Kalau bertentangan (fitur di desain tapi tidak di tiket, warna di luar token, status tanpa label, teks desain berbeda dari aplikasi), laporkan dan tanya; jangan pilih diam-diam. Selisih desain terhadap aplikasi dicatat di tabel `docs/figma_handoff_kasir.md` kolom Catatan.
3a. **Tinjau UI/UX dengan `ui-ux-pro-max`** untuk pekerjaan yang menambah atau mengubah layar atau komponen (lewati untuk pekerjaan backend, kontrak, atau dokumen murni). Panggil skill-nya lewat Skill tool, lalu pakai sebagai daftar periksa: aksesibilitas, area sentuh, keadaan kosong dan galat, hierarki, responsif. Aturan proyek menang atas saran skill itu: warna, jarak, radius, dan tipografi tetap hanya dari token (`kasir_app/lib/theme/tokens.dart`, `docs/design-system.md`), bahasa Indonesia, dan "Partner" bukan "Mitra". Saran yang bertentangan dengan token atau desain pengguna dilaporkan, bukan diterapkan.
4. **Rencana pendek:** `langkah → cek`, termasuk berkas yang terdampak dan tes yang ditulis lebih dulu (nama tes memuat ID kebutuhan).
5. **Kode** sesuai bagian 1 sampai 5. Tampilan mengikuti desain pengguna yang sudah dibaca di langkah 2, tetapi warna, jarak, radius, dan tipografi hanya dari token. Setelah layar jadi, bandingkan hasilnya dengan tangkapan layar frame dan sebut selisihnya di penutup.
6. **Verifikasi** dengan perintah yang berlaku di area itu (misalnya `php artisan test`, `./vendor/bin/pint`, atau format, analyze, dan test untuk `kasir_app`). Laporkan hasil sebenarnya.
6a. **Tinjau kode dengan `code-review`** untuk setiap perubahan kode yang tidak sepele (lewati untuk dokumen, teks, atau konfigurasi kecil). Panggil lewat Skill tool; skill ini memeriksa dua sumbu, Standards (kualitas dan aturan repo) dan Spec (kesesuaian kebutuhan), dengan dua sub-agen. Pemanggilan sub-agen untuk tinjauan ini diizinkan.
   - Titik banding: `main`. Kalau cabang memuat commit di luar tiket ini, pakai commit sebelum pekerjaan tiket dimulai.
   - Spec: isi tiket Jira dan ID kebutuhan dari langkah 1. Pelacak isu sudah ada (Atlassian MCP), jadi jangan minta `/setup-matt-pocock-skills`.
   - Standards: `CLAUDE.md` proyek, `.ai/rules` bila ada, dan design system. Bagian 2 sampai 4 berkas ini menang atas daftar *code smell* skill itu.
   - Perubahan yang menyentuh uang, status pesanan, atau hak akses: Anda sendiri juga membaca diff khusus mencari bug, tanpa sub-agen tambahan. Cek minimal input batas (nol, negatif, kosong, sangat besar), permintaan ganda atau bersamaan, dan peran yang salah.
   - Perbaiki temuan yang benar dan masuk cakupan tugas, jalankan lagi verifikasi langkah 6, dan laporkan temuan yang tidak diperbaiki beserta alasannya.
6b. **Cek keamanan dengan `threat-model`** hanya bila perubahan menyentuh login, peran atau hak akses, uang dan pembayaran, unggahan berkas, rute publik, token, atau rahasia, atau bila pengguna meminta. Panggil lewat Skill tool dalam mode `quick`, dibatasi pada bagian yang berubah. Celah yang terbukti dan masuk cakupan tugas diperbaiki dengan tes lebih dulu; temuan yang butuh aturan bisnis baru ditanyakan.
7. **Penutup:** ringkas berkas yang berubah, hasil tes, asumsi, dan sisa risiko. Sebut specialist yang benar-benar dipanggil lewat Skill tool; jangan mengklaim yang tidak dipanggil. Sarankan cabang dan pesan commit berformat `SCRUM-xxx <deskripsi>`. Jangan commit atau push kalau pengguna belum meminta.

Kalau pekerjaan kode diserahkan ke agen lain (misalnya Codex), jadikan hasil langkah 1 sampai 4 sebagai perintah kerjanya, lalu periksa hasilnya. Tulis aturan specialist yang berlaku (misalnya tes merah dulu) di perintah kerja itu; agen lain belum tentu punya skill-nya.

## 0a. Specialist kondisional

`/kode-ringkas` tetap satu-satunya orkestrator. Specialist di bawah dipanggil lewat Skill tool hanya bila pemicunya terpenuhi, lalu alur kembali ke langkah semula. Tugas kecil boleh tanpa specialist sama sekali. Jira, Figma, commit, dan laporan tetap diurus bagian 0.

| Specialist | Pemicu | Langkah | Batas di proyek ini |
|---|---|---|---|
| `grilling` | Kebutuhan ambigu pada aturan bisnis, keamanan, data, atau perilaku yang terlihat pengguna | 1 sampai 3 | Hanya keputusan yang material. Fakta dicari sendiri, tanpa sub-agen. Tunggu jawaban sebelum kode. |
| `domain-modeling` | Aturan bisnis, entitas, atau relasi data berubah | 3 sampai 4 | Aturan bisnis ditulis di PRD ber-ID. `GLOSSARY.md` dan ADR baru hanya dibuat setelah pengguna setuju. |
| `codebase-design` | Arsitektur atau struktur modul berubah | 4 | Dipakai sebagai acuan, bukan sesi terpisah. Penamaan proyek (Service, Action) menang atas kosakata skill. Ponytail menang soal abstraksi baru. Desain paralel lewat sub-agen hanya bila diminta. |
| `research` | Butuh fakta teknis yang belum terjawab oleh kode, dokumen proyek, atau `search-docs` | Kapan saja | Sumber primer. Catatan disimpan di scratchpad, bukan di repo, kecuali pengguna meminta. |
| `tdd` | Fitur baru atau perilaku sistem berubah | 4 sampai 5 | Tulis *seam* yang diuji di rencana. Seam yang sudah lazim di repo (rute HTTP, Service, widget) dianggap disepakati; seam baru dikonfirmasi dulu. Nama tes memuat ID kebutuhan. |
| `diagnosing-bugs` | Bug, error, atau tes gagal di luar dugaan | Kapan saja | Tes merah yang memang diharapkan pada `tdd` bukan pemicu. |
| `code-review` | Implementasi selesai | 6a | Lihat langkah 6a. |

## 1. Pikir dulu (Karpathy)

- Sebut asumsi yang penting. Kalau ada ambiguitas yang mengubah aturan bisnis, keamanan, data, atau perilaku yang terlihat pengguna, tanya sebelum memilih.
- Kalau ada beberapa tafsiran, tampilkan; jangan pilih diam-diam.
- Kalau ada cara yang lebih sederhana, katakan dan sarankan.
- Kebutuhan yang belum diputuskan (K-01 sampai K-07) tidak boleh ditebak. Pakai konfigurasi dan tanyakan.

## 2. Perubahan terkecil yang tetap lengkap (Ponytail)

Pilih opsi pertama yang benar-benar bekerja:

1. Apakah ini perlu ada? Fitur, opsi, atau fleksibilitas yang tidak diminta dilewati dan disebut dalam satu baris.
2. Sudah ada di kodebase (helper, komponen, service, pola)? Pakai, dengan cara yang sama seperti kode di sekitarnya.
3. Ada di pustaka standar atau fitur platform? Pakai, kecuali proyek punya versinya sendiri.
4. Ada di dependensi yang sudah terpasang? Pakai. Jangan menambah dependensi untuk beberapa baris.
5. Bisa satu baris yang langsung terbaca? Satu baris.
6. Selain itu: kode minimum yang bekerja.

Aturan pendamping:
- Hemat pada solusi, bukan pada cakupan. Selesaikan semua bagian yang dibutuhkan, termasuk pemanggil, tes, dan fixture yang terdampak.
- Tanpa abstraksi, pembungkus, opsi, konfigurasi, atau kode "untuk nanti" yang tidak diminta.
- Bug: cari semua pemanggil fungsi yang disentuh, lalu perbaiki akar masalah sekali di kode bersama.
- Kode yang dipindah atau digabung tetap membawa validasi dan penanganan galatnya.
- Komentar hanya untuk alasan yang tidak terlihat dari kode, satu baris. Jalan pintas yang punya batas diberi komentar `shortcut: <batasnya>, <kapan ditingkatkan>`.

## 3. Bedah (Karpathy)

- Jangan "memperbaiki" kode, komentar, atau format di sekitarnya.
- Cocokkan gaya yang ada, meski Anda akan menulisnya lain.
- Kode mati lama dilaporkan, tidak dihapus.
- Hapus impor, variabel, atau fungsi yang menjadi yatim karena perubahan ini.
- Uji: setiap baris yang berubah harus bisa ditelusuri ke permintaan.

## 4. Tidak boleh dipangkas

Validasi di batas kepercayaan, penanganan galat yang mencegah kehilangan data, keamanan, aksesibilitas, otorisasi di server, dan apa pun yang diminta pengguna. "Terkecil" bukan izin meninggalkan tugas setengah jadi.

## 5. Bukti, bukan klaim (Karpathy)

- Ubah tugas samar jadi target yang bisa dicek: "tambah validasi" berarti tes untuk input tidak valid, lalu buat lolos; "perbaiki bug" berarti tes yang mereproduksi, lalu buat lolos; "refaktor" berarti tes lolos sebelum dan sesudah.
- Logika baru yang tidak sepele (cabang, perulangan, parser, uang, keamanan) meninggalkan satu tes kecil. Perubahan sepele tidak perlu.
- Untuk pekerjaan beberapa langkah, tulis rencana singkat: `langkah → cek`.
- Laporkan hasil tes yang sebenarnya. Jangan menyatakan lolos kalau tidak dijalankan.

## 6. Gaya jawaban (Caveman)

Jawaban di obrolan memakai gaya skill `caveman:caveman`: jawaban dulu, tanpa basa-basi, tanpa pengulangan, satu gagasan per kalimat. Bahasa tetap Indonesia.

- Yang tetap utuh: kode, perintah, jalur berkas, angka, dan teks galat. Kata negasi (tidak, jangan, hanya, kecuali) tidak boleh hilang.
- Kembali ke kalimat penuh untuk peringatan keamanan, aksi yang tidak bisa dibatalkan, urutan langkah yang bisa salah dibaca, pertanyaan atau pilihan untuk pengguna, dan pengguna yang tampak bingung.
- Gaya ini hanya untuk obrolan. Kode, komentar kode, pesan commit, PR, tiket, dan dokumen ditulis normal.
- Berhenti kalau pengguna berkata "stop caveman" atau "normal mode".

## 7. Penutup jawaban

Akhiri dengan satu atau dua baris: apa yang dilewati atau tidak dicek, dan risiko yang harus diketahui pengguna.
