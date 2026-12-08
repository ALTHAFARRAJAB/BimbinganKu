# server (REST API)

**Pemilik:** Anggota A

```bash
dart pub get
dart run bin/server.dart      # http://127.0.0.1:8080
dart test
```

**Isi yang diharapkan:**

- `bin/server.dart`: rute dan respons (pola sama seperti Temuin: `json()`, `buatRouter()`, `logRequests()`)
- `lib/validasi.dart`: aturan validasi slot dan bimbingan, serta perpindahan status (fungsi murni, mudah diuji)
- `lib/penyimpanan.dart`: penyimpanan berkas JSON (`tambah`, `ubah`, `hapus`, `cari`)
- `data/seed.json`: data awal. Berkas `slot.json` dan `bimbingan.json` dibuat saat server berjalan dan tidak dilacak Git
- `test/`: test validasi, aturan 409, dan perpindahan status
- `uji_curl.sh`: skrip uji endpoint (opsional, seperti di Temuin)

Kontrak bentuk data dan endpoint: [`../docs/kontrak.md`](../docs/kontrak.md).
