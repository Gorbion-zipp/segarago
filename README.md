# Tiket Fast Boat Sanur ke Nusa Penida

Aplikasi pemesanan tiket kapal cepat dengan kuota kursi terbatas.

## Identitas Mahasiswa
- **Nama**: Si Ngurah Made Yoga Pradnya Putra
- **NIM**: 2401020060
- **Mata Kuliah**: Pemrograman Mobile (IF23P1903) — TI PAGI2 (Kelas B)

## Fitur Utama
1. **Autentikasi & Verifikasi Identitas**: Login dan Daftar akun (`Domestik` dengan NIK 16 digit / `Asing` dengan Nomor Paspor), dilengkapi tombol login cepat akun demo.
2. **CRUD Jadwal Kapal Cepat**: Tambah, lihat, ubah, dan hapus jadwal keberangkatan (`Sanur -> Nusa Penida` & `Nusa Penida -> Sanur`) beserta kapasitas & sisa kursi real-time.
3. **Pemesanan & Kalkulasi Harga Real-Time**:
   - Dewasa: Domestik Rp200.000, Asing Rp300.000.
   - Anak (2–11 tahun): 50% dari tarif dewasa.
   - Pulang Pergi: Total sekali jalan × 2, diskon 10%.
   - Validasi otomatis: pemesanan ditolak jika sisa kursi tidak mencukupi.
4. **E-Ticket & QR Code**: Kode booking unik (`FB-2026XXXX`) lengkap dengan QR Code (`qr_flutter`), ubah pemesanan, hapus riwayat, dan pembatalan tiket.
5. **Pembatalan & Hitungan Refund**:
   - `>= 24 jam` sebelum berangkat: refund 75%
   - `6 jam <= selisih < 24 jam`: refund 50%
   - `< 6 jam`: refund 0%
   - Sisa kursi otomatis kembali ke jadwal terkait.

## Cara Menjalankan
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Screenshot Aplikasi
*(Tambahkan minimal 4 screenshot aplikasi di bawah ini sebelum pengumpulan)*
1. Halaman Login / Daftar Akun
2. Halaman Jadwal Kapal Cepat
3. Halaman Form Pemesanan & Rincian Harga Real-Time
4. Halaman Detail E-Ticket (QR Code) & Pembatalan
