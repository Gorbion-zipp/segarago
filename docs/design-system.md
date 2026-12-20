# Design System — SegaraGo (Tiket Fast Boat Sanur ke Nusa Penida)

Dokumen ini disusun menggunakan panduan **ui-ux-pro-max** dan **design-system** dengan gaya *Minimalism & Swiss Style* (meniru arsitektur dan kerapian aplikasi **Targetin**) untuk stack **Flutter (Material 3)**.

---

## 1. Palet Warna (Santorini Blue)

Menggunakan palet warna pilihan pengguna (**Santorini Blue**):
- **Deep Santorini Blue**: `#325372`
- **Santorini Sky Blue**: `#4C9ACC`
- **Cloud Gray**: `#E4E3E6`

### Mode Terang (Light Mode)
| Token | Hex | Penggunaan |
|---|---|---|
| `primary` / `santoriniDeep` | `#325372` | Warna utama brand, header hero, kartu jadwal unggulan, tombol utama |
| `onPrimary` | `#FFFFFF` | Teks/ikon di atas `primary` |
| `secondary` / `santoriniSky` | `#4C9ACC` | Aksen gradien hero, indikator rute aktif, tombol highlight |
| `primaryContainer` | `#DFEEF7` | Latar chip aktif & indikator navigasi |
| `outlineVariant` / `santoriniCloud` | `#E4E3E6` | Border kartu, divider, latar halus |
| `background` / `surface` | `#F4F6F9` | Latar belakang utama layar |
| `cardBg` | `#FFFFFF` | Latar belakang `Card` standar |
| `onSurface` | `#1A2938` | Teks utama |
| `onSurfaceVariant` | `#5A6B7C` | Teks sekunder, label, subtitle |

### Mode Gelap (Dark Mode)
| Token | Hex | Penggunaan |
|---|---|---|
| `primary` / `santoriniSky` | `#4C9ACC` | Aksi utama, highlight aktif |
| `background` / `darkSurface` | `#0E1721` | Latar belakang utama layar |
| `cardBg` / `darkCard` | `#162433` | Latar belakang `Card` standar |
| `outlineVariant` / `darkBorder` | `#263B52` | Garis pemisah dan border kartu |
| `onSurface` | `#F1F5F9` | Teks utama |
| `onSurfaceVariant` | `#9AB0C6` | Teks sekunder, label, subtitle |

---

## 2. Tipografi (Typography)

Seluruh angka **jam keberangkatan, harga Rupiah, kode booking, dan sisa kursi** menggunakan `FontFeature.tabularFigures()` agar sejajar rapi di kartu maupun daftar.

---

## 3. Fitur Tampilan Bergaya Targetin
1. **Animated Splash Screen** (`lib/widgets/fastboat_splash_screen.dart`): animasi vektor gelombang laut `#4C9ACC` & kapal cepat meluncur di atas gradien Santorini Blue `#325372 → #4C9ACC`.
2. **Pengaturan Tema Persisten** (`lib/providers/theme_provider.dart` & `lib/screens/settings_screen.dart`): ikon gerigi di pojok kanan atas untuk mengatur **Ikuti Sistem / Mode Terang / Mode Gelap**, ringkasan **Aturan Harga & Refund**, **Reset Data Demo**, **Akun & Logout**, dan **Identitas Mahasiswa**.
3. **App Icon / Logo** (`assets/icon/app_icon.jpg`): ikon kapal cepat minimalis bergaya Swiss dengan palet Santorini Blue.
