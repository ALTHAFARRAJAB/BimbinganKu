# 🎓 BimbinganKu

Aplikasi mobile untuk **menjadwalkan dan mencatat bimbingan** antara mahasiswa tingkat akhir dan dosen pembimbing.
Tugas Besar **Pengembangan Aplikasi Bergerak (PAB)** · Kelompok 06 · Telkom University.

> Acuan pola kode: proyek **Temuin** (P2 sampai P12). Rancangan lengkap ada di [`docs/`](docs/).

---

## 📌 Masalah

Bimbingan tugas akhir umumnya diatur lewat chat pribadi: jadwal bertabrakan, mahasiswa tidak tahu status pengajuannya,
dan arahan hasil bimbingan tidak tercatat sehingga mudah terlupa.

| Pengguna | Kebutuhan |
|---|---|
| Mahasiswa tingkat akhir | Mengajukan jadwal, mengetahui status, mengingat arahan dosen |
| Dosen pembimbing | Membuka slot, menyetujui atau menolak, mencatat hasil bimbingan |

## ✨ Fitur Inti (MVP)

| No. | Fitur | Pengguna |
|---|---|---|
| 1 | **Kelola slot bimbingan**: buka, ubah, hapus. Slot bentrok ditolak server (409) | Dosen |
| 2 | **Ajukan bimbingan**: pilih slot, isi topik dan tautan dokumen | Mahasiswa |
| 3 | **Persetujuan**: setujui atau tolak dengan alasan | Dosen |
| 4 | **Catatan dan riwayat**: hasil bimbingan dan tindak lanjut yang dapat dicentang | Keduanya |
| 5 | **Notifikasi lokal**: perubahan status dan pengingat H-1 | Keduanya |

**Fitur pembeda:** catatan hasil bimbingan dengan daftar tindak lanjut, sehingga riwayat menjadi "ingatan" progres tugas akhir.
**Di luar lingkup:** obrolan, unggah berkas langsung, sinkronisasi kalender, notifikasi push lintas perangkat.

## 🖼️ Wireframe

![Wireframe 8 layar](docs/wireframe.png)

## 👥 Tim

| Anggota | Peran | Nama | NIM | GitHub |
|---|---|---|---|---|
| A | Server dan API | [ISI] | [ISI] | [ISI] |
| B | Data dan state | [ISI] | [ISI] | [ISI] |
| C | Layar mahasiswa | [ Muhammad Althaf Arrajab ] | [ 102022300422 ] | [ISI] |
| D | Layar dosen dan komponen bersama | [ISI] | [ISI] | [ISI] |
| E | Notifikasi, pengaturan, pengujian | Muhammad Althaf] | [ISI] | [ISI] |

## 🗂️ Struktur Folder

```text
BimbinganKu/
├── bimbingan_ku/                 # Aplikasi Flutter
│   ├── lib/
│   │   ├── main.dart                    # B: titik awal + MultiProvider
│   │   ├── app/                         # B dan D: tema, format
│   │   ├── data/
│   │   │   ├── models/                  # B: Slot, Bimbingan, StatusBimbingan
│   │   │   └── services/                # B: API; E: notifikasi
│   │   ├── state/                       # B: stores; E: pengaturan
│   │   └── ui/                          # satu fitur = satu folder
│   │       ├── utama/                   # B: navigasi bawah menurut peran
│   │       ├── beranda/                 # C: beranda mahasiswa
│   │       ├── form/                    # C: form ajukan
│   │       ├── detail/                  # C: detail bimbingan
│   │       ├── riwayat/                 # C: riwayat
│   │       ├── dosen/                   # D: beranda dosen, form slot, catatan
│   │       ├── profil/                  # E: profil dan pengaturan
│   │       └── widgets/                 # D: komponen bersama
│   └── test/                            # E: widget test (+ data contoh)
├── server/                       # A: REST API (Dart Shelf)
│   ├── bin/server.dart
│   ├── lib/
│   ├── data/                            # seed.json
│   └── test/
├── docs/                         # rancangan, wireframe, kontrak antaranggota
├── screenshots/                  # tangkapan layar untuk laporan
├── CONTRIBUTING.md               # alur Git dan aturan kode
└── README.md
```

Setiap folder berisi `README.md` kecil yang menyebut **pemilik** dan **isi yang diharapkan**.

## 🔌 API Ringkas

| Endpoint | Fungsi | Kode khusus |
|---|---|---|
| `GET /api/slot?dosen=&terbuka=true` | Daftar slot | |
| `POST` `PUT` `DELETE` `/api/slot/{id}` | Buka, ubah, hapus slot | 409 jika bentrok |
| `GET /api/bimbingan?mahasiswa=&dosen=&status=` | Daftar bimbingan | |
| `POST /api/bimbingan` | Mahasiswa mengajukan | 409 jika slot terisi |
| `PATCH /api/bimbingan/{id}` | Ubah status, alasan, catatan, centang tindak lanjut | 400 jika status tidak sah |
| `DELETE /api/bimbingan/{id}` | Batalkan pengajuan (hanya saat `diajukan`) | 204 |

Status: `diajukan` → `disetujui` atau `ditolak`; `disetujui` → `selesai` atau `dibatalkan`.
Rincian ada di [`docs/kontrak.md`](docs/kontrak.md).

## 🚀 Menjalankan

**Server**
```bash
cd server
dart pub get
dart run bin/server.dart          # http://127.0.0.1:8080
```

**Aplikasi** (sekali di awal: membuat folder platform Android)
```bash
cd bimbingan_ku
flutter create --project-name bimbingan_ku --platforms=android .
git checkout -- lib test pubspec.yaml analysis_options.yaml   # kembalikan berkas template jika tertimpa
flutter pub get
adb reverse tcp:8080 tcp:8080     # HP fisik terhubung ke server di laptop
flutter run
```

**Pengujian dan kualitas kode**
```bash
cd bimbingan_ku && dart format . && flutter analyze && flutter test
cd ../server && dart format . && dart test
```

## 🤝 Alur Kerja Tim

Satu cabang per peran, digabung lewat pull request. Aturan lengkap di [`CONTRIBUTING.md`](CONTRIBUTING.md).

| Anggota | Cabang |
|---|---|
| A | `fitur/server` |
| B | `fitur/data-state` |
| C | `fitur/ui-mahasiswa` |
| D | `fitur/ui-dosen` |
| E | `fitur/notifikasi` |

## ✅ Status Progres

- [ ] **A** Endpoint slot dan bimbingan, aturan 409, test server
- [ ] **B** Model, service, stores, `MultiProvider`, navigasi utama
- [ ] **C** Layar 1, 2, 3, dan 7 (mahasiswa)
- [ ] **D** Layar 4, 5, dan 6 (dosen) dan komponen bersama
- [ ] **E** Notifikasi, pengaturan (layar 8), pengujian, uji di HP

**Checklist Tugas Besar 1 (P13)**
- [ ] Dokumen rancangan PDF (maksimal 5 halaman)
- [ ] Semua layar MVP ada dan bisa dinavigasi
- [ ] Tema, warna, dan font konsisten
- [ ] Setiap daftar punya keadaan memuat, error, dan kosong
- [ ] Form punya validasi dengan pesan yang jelas
- [ ] Struktur folder per fitur, dan `flutter analyze` tanpa masalah
- [ ] Minimal satu fitur memakai notifikasi lokal
- [ ] Berjalan di HP, dicoba di layar kecil dan besar

## 📸 Tangkapan Layar

Letakkan di [`screenshots/`](screenshots/) (lihat penamaan di folder tersebut).

## 📄 Lisensi

MIT. Lihat [`LICENSE`](LICENSE).
