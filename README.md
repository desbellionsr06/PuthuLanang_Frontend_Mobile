# 🎋 Puthu Lanang Malang — Aplikasi Mobile Pelanggan (Flutter)

> **Ujian Akhir Semester (UAS) — Pemrograman Mobile (`VTS50032`)**  
> **Fakultas Vokasi, Universitas Brawijaya** · **Semester Ganjil 2026**  
> Aplikasi Mobile *Smart Takeaway*, Pemesanan Digital, Estimasi Antrean Berbasis AI, dan Manajemen Riwayat Pesanan untuk Kuliner Legendaris **Puthu Lanang Celaket Malang (Est. 1935)**.

---

## 👥 Anggota Kelompok & Pembagian Tugas

| No | Nama Anggota | Akun GitHub | Peran & Pembagian Tugas Utama |
| :-: | :--- | :--- | :--- |
| 1 | **Muhammad Rendy Ramadhani** | `@Rendirmdhnii` | **Full-Stack Developer — Auth, User Management & Order History**: Autentikasi JWT & OTP WhatsApp, validasi sesi & hashing password (`scrypt`), profil pengguna & ganti password (`/api/auth/me`, `/api/auth/profile`, `/api/auth/change-password`), riwayat pesanan & filter/pencarian (`OrdersView`, `OrdersViewModel`, `OrderModel`), manajemen pelanggan & riwayat pesanan per pelanggan di Web Admin (`/admin/users`), unit testing Flutter, serta rilis APK. |
| 2 | **Desbellion Seccar** | `@desbellionsr06` | **Full-Stack Developer — Menu, AI & Payment Integration**: Katalog & CRUD Menu, integrasi pembayaran Midtrans Snap (QRIS & Transfer), layanan AI Gemini (`AI Smart Queue Estimator` & `Smart Puthu Recommender`), alur verifikasi AI Manajer, serta deployment Backend Railway. |
| 3 | **Rayhan Kurnia** | `@rayhankurnia18-arch` | **Frontend & UI/UX Developer**: Desain antarmuka *Heritage Dark Wood*, dashboard analitik penjualan, komponen responsif Web Admin, serta penyempurnaan pengalaman pengguna (*micro-interactions* & *skeleton loaders*). |

---

## 🔗 Ekosistem Repositori & Production URL

| Komponen | Stack | Repositori / Endpoint Live |
| :--- | :--- | :--- |
| **Backend REST API (Live)** | Express.js + TypeScript + MySQL 8 | `https://puthulanangbackend-production.up.railway.app` · [PuthuLanang_Backend](https://github.com/desbellionsr06/PuthuLanang_Backend) |
| **Dashboard Web Admin** | Next.js 16 (App Router) + Auth.js v5 | [PuthuLanang_Frontend_Admin](https://github.com/desbellionsr06/PuthuLanang_Frontend_Admin) |
| **Aplikasi Mobile Pelanggan** | Flutter (Clean Architecture + MVVM) | [PuthuLanang_Frontend_Mobile](https://github.com/desbellionsr06/PuthuLanang_Frontend_Mobile) |

---

## 📌 Deskripsi Proyek & Fitur Utama

**Puthu Lanang Malang** adalah aplikasi mobile pelanggan yang terhubung secara real-time dengan Backend Railway dan Dashboard Web Admin untuk memangkas antrean fisik di Gerai Pusat Celaket Malang (jam operasional **17:30 – 21:30 WIB**).

### Fitur Utama Aplikasi Mobile
1. **🔐 Autentikasi JWT & Verifikasi OTP WhatsApp**
   - Login pelanggan (`POST /api/auth/user-login`), registrasi dengan OTP WhatsApp via Fonnte (`POST /api/auth/send-otp`, `POST /api/auth/verify-otp`), serta lupa password berbasis OTP (`POST /api/auth/forgot-password`).
   - Penyimpanan sesi JWT aman pada `SharedPreferences` dengan sinkronisasi sesi otomatis saat aplikasi dibuka (`POST /api/auth/verify-session`).
   - Validasi input ketat (`Validators`: normalisasi nomor `+62`/`08`, panjang password minimal 6 karakter, dan OTP 4 digit).
2. **🍱 Eksplorasi Katalog Menu & Cerita Pusaka 1935**
   - Katalog jajanan tradisional (*Puthu Bambu*, *Klepon*, *Cenil*, *Lupis*, *Paket Campur*, *Box Besek Hampers*) tersinkronisasi langsung dari database MySQL (`GET /api/menu`).
   - Keranjang belanja interaktif (*floating cart bar*) dan detail outlet berbasis lokasi GPS (`geolocator`).
3. **🛒 Smart Takeaway Checkout & Pembayaran Digital**
   - Pemilihan jadwal pengambilan (*Takeaway Sekarang* atau *Jadwal Jam*) serta catatan khusus untuk dapur.
   - Mendukung pembayaran **Tunai (Cash)** di kasir maupun pembayaran digital **QRIS / Transfer Bank** terintegrasi **Midtrans Snap** (`POST /api/orders`).
4. **📜 Riwayat Pesanan, Filter Status & E-Tiket QR**
   - Daftar riwayat pesanan milik akun (`GET /api/orders`) lengkap dengan filter status (*Semua*, *Aktif*, *Selesai*, *Dibatalkan*), kolom pencarian, ringkasan statistik belanja, dan status pembayaran.
   - E-Tiket digital lengkap dengan nomor antrean, kode QR (`qr_flutter`), detail invoice (`GET /api/orders/invoice/:id`), estimasi waktu siap kukus, serta tombol konfirmasi pesanan selesai (`PATCH /api/orders/:id/complete`).
5. **🤖 Fitur AI Terverifikasi (Gemini AI + Human-in-the-Loop)**
   - **AI Smart Queue Estimator** (`POST /api/ai/queue-estimator`): memprediksi tingkat kepadatan gerai dan estimasi waktu tunggu berdasarkan hari, slot jam, dan jarak GPS pengguna.
   - **Smart Puthu Recommender** (`POST /api/ai/recommendation`): merekomendasikan kombinasi menu berdasarkan preferensi rasa dan anggaran pelanggan.
   - **Verified AI Insight** (`GET /api/ai/verified-latest`): menampilkan hasil prediksi AI yang telah diverifikasi oleh Manajer melalui Web Admin.
6. **👤 Profil Akun & Notifikasi Pesanan**
   - Menampilkan identitas pengguna, ID akun, status sesi JWT aktif, statistik transaksi, tombol sinkronisasi profil ke database, notifikasi status pesanan (`GET /api/notifications/me`), dan konfirmasi logout.

---

## 🏗️ Arsitektur Sistem & Arsitektur Flutter

### 1. Arsitektur Sistem End-to-End

```mermaid
flowchart LR
    M["Flutter Mobile App\n(Pelanggan - Clean Architecture + MVVM)"]
    W["Next.js Web Admin\n(Owner / Kasir - Auth.js + Bearer JWT)"]
    B["Express.js + TypeScript REST API\n(Railway Production)"]
    DB[("MySQL 8 Database\n8 Tabel Terstruktur")]
    AI["Google Gemini AI\n(Queue & Recommender)"]
    PAY["Midtrans Snap API\n(QRIS / Transfer)"]
    WA["Fonnte WhatsApp API\n(OTP & Notifikasi)"]

    M -->|"HTTPS + Bearer JWT"| B
    W -->|"HTTPS + Bearer JWT"| B
    B --> DB
    B --> AI
    B --> PAY
    B --> WA
```

### 2. Arsitektur Flutter: Clean Architecture + MVVM

Kode sumber di `lib/` dipisahkan secara tegas berdasarkan fitur (*feature-first*) dan lapisan tanggung jawab (*Clean Architecture*) dengan pola **MVVM** (*Model-View-ViewModel*), Dependency Injection via `get_it`, State Management via `provider` & `flutter_riverpod`, dan navigasi deklaratif via `go_router`.

```text
PuthuLanang_Frontend_Mobile/
├── lib/
│   ├── main.dart                          # Entry point & inisialisasi DI + Router
│   ├── core/
│   │   ├── di/injection.dart              # Service Locator (get_it) untuk Repository, UseCase, ViewModel
│   │   ├── router/app_router.dart         # Navigasi deklaratif GoRouter
│   │   └── theme/app_theme.dart           # Tema warna Heritage Dark Wood, Amber Aren, Pandan
│   ├── services/
│   │   ├── api_service.dart               # HTTP Client ke Backend Railway (tanpa API key hardcoded)
│   │   ├── location_service.dart          # GPS & perhitungan jarak ke Gerai Celaket
│   │   └── notification_service.dart      # Local push notification
│   ├── state/app_state.dart               # Global app session & cart state
│   ├── utils/validators.dart              # Validasi & normalisasi form (WA, password, OTP)
│   ├── widgets/                           # Reusable UI components (AppCard, MenuCard, FloatingNavBar, dll.)
│   └── features/
│       ├── auth/
│       │   ├── data/repositories/         # AuthRepositoryImpl (API + SharedPreferences)
│       │   ├── domain/entities/           # AuthSession
│       │   ├── domain/repositories/       # Kontrak AuthRepository
│       │   ├── domain/usecases/           # LoginUser, SendAuthOtp, VerifyAuthOtp, ResetPassword, RestoreAuthSession, SyncUserSession, LogoutUser
│       │   └── presentation/              # AuthViewModel (ChangeNotifier) & AuthView
│       ├── menu/                          # Data, Domain (GetMenuCatalog, GetOutlets), Presentation (HomeView, MenuView, StoryView)
│       ├── checkout/                      # Data, Domain (CreateCheckoutOrder, ValidateCheckoutInput), Presentation (CheckoutView, TakeawayView)
│       ├── orders/
│       │   ├── data/                      # OrderModel & OrdersRepositoryImpl
│       │   ├── domain/                    # OrderEntity, OrdersRepository, GetOrderHistory, GetOrderInvoice, ProcessDigitalPayment, CompleteOrder
│       │   └── presentation/              # OrdersViewModel, OrdersView, PaymentView, TicketView
│       ├── ai_insight/                    # Data, Domain (CalculateQueueEstimate, GetMenuRecommendation, GetLatestVerifiedInsight), Presentation (AiInsightView)
│       └── profile/                       # Data, Domain (UserProfile, Notifications UseCases), Presentation (ProfileViewModel, ProfileView, NotificationsView)
└── test/
    ├── auth_and_validators_test.dart      # Unit test Validators, ApiService baseUrl, AuthSession, Restore & Sync Session
    └── order_history_and_profile_test.dart # Unit test OrderModel, OrdersViewModel filter/search, & UserProfile
```

---

## 🗄️ Struktur Database MySQL & Alur Fitur AI

Skema database (`PuthuLanang_Backend-1/database/schema.sql`) terdiri dari **8 tabel** dalam **3 kategori utama**:

| Kategori | Nama Tabel | Fungsi & Relasi Utama |
| :--- | :--- | :--- |
| **1. Pengguna & RBAC** | `roles` | Daftar peran RBAC (`1: customer`, `2: owner`, `3: cashier`, `4: manager`). |
| | `users` | Data akun pelanggan & admin (`role_id`, `nama`, `no_whatsapp`, `password` scrypt hash, `fcm_token`, `is_verified`). |
| | `otp_codes` | Penyimpanan sementara kode OTP 4 digit beserta `expires_at` (5 menit) untuk registrasi & reset password. |
| **2. Data Master** | `menu` | Katalog produk jajanan (harga, kategori, stok, estimasi waktu kukus, takaran porsi, URL gambar Cloudinary). |
| | `outlets` | Data gerai fisik beserta koordinat GPS (`latitude`, `longitude`) dan `kapasitas_slot`. |
| **3. Transaksi, Notifikasi & AI** | `orders` | Transaksi pesanan (`user_id`, `pickup_date`, `pickup_time`, `total`, `payment_method`, `payment_status`, `snap_token`, `qr_token`, `antrean`, `status`, `estimated_minutes`, `estimated_ready_at`). |
| | `ai_predictions_logs` | Log terstruktur input teranonimisasi & output tervalidasi dari Gemini AI beserta status verifikasi Manajer (`pending` / `verified` / `rejected`). |
| | `push_notifications_log` | Riwayat notifikasi status pesanan per pengguna (`title`, `body`, `status`, `is_read`). |

### Mekanisme Keamanan & Alur Fitur AI
- **Zero Hardcoded API Key di Klien**: Kunci Gemini AI, Midtrans Server Key, dan token Fonnte hanya disimpan di environment server Railway. Aplikasi Flutter hanya berkomunikasi ke endpoint REST API Railway menggunakan `Authorization: Bearer <jwt_token>`.
- **Prompt Sanitization & Validation**: Input pengguna disanitasi (`promptSanitizer.ts`) dan output JSON dari Gemini divalidasi (`aiValidator.ts`) sebelum disimpan ke `ai_predictions_logs`.
- **Human-in-the-Loop Verification**: Hasil prediksi AI masuk dengan status `pending` dan dapat ditinjau, disetujui (`verified`), atau ditolak (`rejected`) oleh Manajer pada halaman `/admin/ai-verification` di Web Admin.

---

## 📦 Daftar Package & Library (`pubspec.yaml`)

| Package | Versi | Kegunaan |
| :--- | :--- | :--- |
| `http` | `^1.5.0` | Komunikasi REST API ke Backend Railway dengan header `Authorization: Bearer <token>`. |
| `provider` | `^6.1.5+1` | State management MVVM (`ChangeNotifier` pada ViewModel & `AppState`). |
| `flutter_riverpod` | `^2.5.1` | Reactive provider layer untuk manajemen state modular. |
| `get_it` | `^7.7.0` | Dependency Injection / Service Locator untuk Clean Architecture. |
| `go_router` | `^14.2.0` | Routing deklaratif & proteksi navigasi antar halaman. |
| `shared_preferences` | `^2.5.3` | Persistensi sesi autentikasi JWT & data lokal pelanggan. |
| `qr_flutter` | `^4.1.0` | Render kode QR E-Tiket pengambilan pesanan di gerai. |
| `geolocator` | `^13.0.1` | Deteksi lokasi GPS untuk menghitung jarak ke Gerai Celaket pada fitur AI Queue Estimator. |
| `flutter_local_notifications` | `^17.2.4` | Notifikasi lokal perubahan status pesanan. |
| `url_launcher` | `^6.3.2` | Membuka halaman pembayaran Midtrans Snap & navigasi Google Maps gerai. |
| `google_fonts` | `^9.0.0` | Tipografi modern & konsisten sesuai tema Heritage. |
| `flutter_svg` | `^2.3.0` | Render ikon dan aset vektor SVG. |
| `flutter_lints` / `flutter_test` | `^5.0.0` / SDK | Analisis statis kode (`0 issues`) & pengujian unit otomatis. |

---

## 🚀 Cara Instalasi, Pengujian & Menjalankan Aplikasi / APK

### Opsi A: Instalasi Langsung File APK Rilis (Disarankan untuk Pengujian Perangkat Android)
1. Unduh file **`app-release.apk`** terbaru melalui halaman **GitHub Releases** repositori ini.
2. Salin/buka file `app-release.apk` pada smartphone Android (Android 7.0+).
3. Izinkan instalasi dari sumber tidak dikenal (*Install unknown apps*) bila diminta, lalu tekan **Install**.
4. Aplikasi sudah langsung terhubung ke backend produksi Railway (`https://puthulanangbackend-production.up.railway.app`) tanpa konfigurasi tambahan.

### Opsi B: Menjalankan dari Source Code (Development)
Pastikan **Flutter SDK** (`>=3.4.0 <4.0.0`) sudah terpasang.

```bash
# 1. Clone repositori
git clone https://github.com/desbellionsr06/PuthuLanang_Frontend_Mobile.git
cd PuthuLanang_Frontend_Mobile

# 2. Unduh seluruh dependensi
flutter pub get

# 3. Jalankan analisis statis & unit test
flutter analyze
flutter test

# 4. Jalankan aplikasi di Emulator / Perangkat (terhubung ke Backend Railway)
flutter run --dart-define=API_BASE_URL=https://puthulanangbackend-production.up.railway.app
```

### Build APK Rilis Mandiri
```bash
flutter build apk --release --dart-define=API_BASE_URL=https://puthulanangbackend-production.up.railway.app
```
Hasil build berada di: `build/app/outputs/flutter-apk/app-release.apk`.

---

## 📸 Screenshot Antarmuka (Mobile & Web Admin)

> Lampirkan hasil tangkapan layar terbaru di folder `docs/screenshots/` sebelum pengumpulan final apabila ingin mengganti placeholder di bawah.

### 1. Aplikasi Mobile Flutter (Pelanggan)
| Fitur / Layar | Screenshot |
| :--- | :--- |
| **Login, Registrasi & OTP WhatsApp** | ![Mobile Auth](https://via.placeholder.com/360x760.png?text=Mobile+Auth+%26+OTP+WhatsApp) |
| **Beranda & Katalog Menu Pusaka** | ![Mobile Home & Menu](https://via.placeholder.com/360x760.png?text=Mobile+Home+%26+Katalog+Menu) |
| **Checkout & Pembayaran Midtrans / Cash** | ![Mobile Checkout](https://via.placeholder.com/360x760.png?text=Mobile+Checkout+%26+Payment) |
| **Riwayat Pesanan, Filter & E-Tiket QR** | ![Mobile Order History](https://via.placeholder.com/360x760.png?text=Mobile+Riwayat+Pesanan+%26+QR) |
| **AI Smart Queue Estimator & Recommender** | ![Mobile AI Insight](https://via.placeholder.com/360x760.png?text=Mobile+AI+Queue+%26+Recommender) |
| **Profil Pengguna & Sinkronisasi Sesi JWT** | ![Mobile Profile](https://via.placeholder.com/360x760.png?text=Mobile+Profil+%26+Sesi+JWT) |

### 2. Dashboard Web Admin (Owner & Kasir)
| Fitur / Halaman | Screenshot |
| :--- | :--- |
| **Login Admin & Profil Keamanan Akun** | ![Web Admin Login](https://via.placeholder.com/1200x675.png?text=Web+Admin+Login+%26+Profil+JWT) |
| **Dashboard Pesanan & Filter Status Real-time** | ![Web Admin Dashboard](https://via.placeholder.com/1200x675.png?text=Web+Admin+Dashboard+Orders) |
| **Manajemen Pelanggan & Riwayat per User** | ![Web Admin Users](https://via.placeholder.com/1200x675.png?text=Web+Admin+Users+%26+Order+History) |
| **Verifikasi AI Manajer & Kelola Menu** | ![Web Admin AI & Menu](https://via.placeholder.com/1200x675.png?text=Web+Admin+AI+Verification+%26+Menu) |

---

## 📄 Informasi Akademik
- **Mata Kuliah**: Pemrograman Mobile (`VTS50032`)
- **Institusi**: Fakultas Vokasi, Universitas Brawijaya
- **Proyek**: Sistem *Smart Takeaway* & Manajemen Operasional **Puthu Lanang Celaket Malang (Est. 1935)**

---

## Frontend UI/UX Design System

### Identitas Visual

- Palet utama: cokelat gelap `#17110C`, cokelat sekunder `#241913`, krem `#F8F4EC`, emas `#E69616`, hijau `#2E7D32`, dan warna teks muted `#C5B8A8`.
- Bentuk kartu menggunakan sudut 12–22 piksel, border tipis, dan shadow ringan untuk menjaga hierarki visual tanpa menghilangkan identitas *heritage dark wood*.
- Penggunaan status mengikuti makna: emas untuk antrean/perhatian, hijau untuk tersedia/berhasil, dan merah untuk habis/error.
- Transisi visual menggunakan durasi pendek 180–250 ms dengan kurva `easeOutCubic` atau `easeOutBack` untuk micro-interaction.

### Komponen Reusable

- `AppCard`: container kartu konsisten untuk section dan ringkasan.
- `MenuCard`: kartu katalog dengan kategori, rating, stok, quantity stepper, detail bottom sheet, dan fallback gambar.
- `ProductImage`: tampilan gambar produk serta fallback visual yang konsisten.
- `FloatingCartBar`: ringkasan keranjang tetap yang muncul saat item aktif.
- `FloatingNavBar`: navigasi utama dengan state selected, haptic feedback, dan semantic label.
- `EntranceMotion` dan `AnimatedPressWrapper`: animasi masuk dan press yang konsisten di seluruh layar.

### Responsivitas dan Aksesibilitas

- Gunakan `SafeArea`, `MediaQuery.paddingOf`, `Expanded`, `Flexible`, dan `FittedBox` pada area sempit.
- Hindari teks statis yang dapat meluber; gunakan `maxLines`, `overflow`, dan pemisah responsif.
- Ikon aksi penting wajib memiliki `tooltip` atau `Semantics` yang menjelaskan fungsinya.
- Dialog konfirmasi digunakan untuk tindakan penghapusan agar tidak terjadi secara tidak sengaja.
- Progress checkout disajikan dalam tahapan visual gerai, pengambilan, dan pembayaran.

### Pengujian Frontend

- Jalankan pemeriksaan kode dengan `dart format <file>` dan `flutter analyze`.
- Jalankan seluruh unit/widget test dengan `flutter test`.
- Widget test katalog tersedia di `test/menu_ui_test.dart` untuk verifikasi hierarki kartu, status stok, harga, dan detail produk.
- Jalankan pemeriksaan web dengan `flutter build web` sebelum merilis branch frontend.
