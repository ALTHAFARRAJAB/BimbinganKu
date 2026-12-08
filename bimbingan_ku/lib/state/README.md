# bimbingan_ku/lib/state

**Pemilik:** B (stores), E (pengaturan)

**Isi yang diharapkan:**

- `slot_store.dart` dan `bimbingan_store.dart` (ChangeNotifier)
- `pengaturan.dart` (E): peran, nama, sakelar notifikasi, pengingat H-1 (shared_preferences)

**Catatan:**

- Setiap perubahan data memanggil `notifyListeners()`.
- Halaman memakai `context.watch` di `build()` dan `context.read` di dalam fungsi aksi.
