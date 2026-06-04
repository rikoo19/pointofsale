# POS Mobile App

Aplikasi Point of Sale (POS) mobile yang dibangun dengan Flutter untuk proyek skripsi. Aplikasi ini menyediakan solusi lengkap untuk mengelola penjualan, inventori, dan laporan bisnis.

## 🚀 Fitur Utama

### 📊 Dashboard
- Ringkasan penjualan harian
- Statistik transaksi real-time
- Monitoring stok produk
- Quick actions untuk akses cepat

### 💰 Point of Sale (POS)
- Interface penjualan yang intuitif
- Keranjang belanja interaktif
- Multiple metode pembayaran (Tunai, Kartu, E-Wallet)
- Checkout yang mudah dan cepat

### 📦 Manajemen Produk
- CRUD produk lengkap
- Kategorisasi produk
- Monitoring stok dan alert stok menipis
- Search dan filter produk
- Barcode support (ready)

### 📋 Riwayat Transaksi
- Daftar transaksi lengkap
- Filter berdasarkan tanggal dan status
- Detail transaksi komprehensif
- Export data (ready untuk implementasi)

### 📈 Laporan & Analytics
- Laporan penjualan harian/mingguan/bulanan
- Analisis produk terlaris
- Statistik metode pembayaran
- Dashboard analytics

### ⚙️ Pengaturan
- Manajemen profil pengguna
- Pengaturan toko
- Backup & restore data
- Konfigurasi pajak dan diskon

## 🛠 Teknologi

- **Framework**: Flutter 3.x
- **Language**: Dart
- **State Management**: Provider
- **Navigation**: GoRouter
- **Database**: SQLite (sqflite)
- **Local Storage**: SharedPreferences

## 📱 Arsitektur

```
lib/
├── core/
│   ├── models/          # Data models
│   ├── providers/       # State management
│   ├── services/        # Business logic & database
│   ├── routes/          # Navigation setup
│   ├── theme/           # UI theming
│   └── widgets/         # Reusable widgets
├── features/
│   ├── auth/            # Authentication
│   ├── dashboard/       # Dashboard & home
│   ├── pos/             # Point of Sale
│   ├── products/        # Product management
│   ├── transactions/    # Transaction history
│   ├── reports/         # Analytics & reports
│   └── settings/        # App settings
└── main.dart
```

## 🚀 Instalasi & Setup

### Prerequisites
- Flutter SDK (3.0.0 atau lebih baru)
- Dart SDK
- Android Studio / VS Code
- Android/iOS Emulator atau Physical Device

### Langkah Instalasi

1. **Clone Repository**
   ```bash
   git clone <repository-url>
   cd pos-mobile-app
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run Application**
   ```bash
   flutter run
   ```

### Demo Login
- **Email**: admin@pos.com
- **Password**: (any password)

## 📋 Dependencies

### Core Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1           # State management
  go_router: ^12.1.3         # Navigation
  sqflite: ^2.3.0           # Local database
  shared_preferences: ^2.2.2 # Local storage
  intl: ^0.18.1             # Internationalization
```

### UI & UX
```yaml
  cupertino_icons: ^1.0.6
  flutter_svg: ^2.0.9
  cached_network_image: ^3.3.0
  flutter_form_builder: ^9.1.1
  form_builder_validators: ^9.1.0
```

### Networking & APIs
```yaml
  http: ^1.1.0
  dio: ^5.3.2
```

### Additional Features
```yaml
  mobile_scanner: ^3.5.2      # QR/Barcode scanner
  pdf: ^3.10.7               # PDF generation
  printing: ^5.11.1          # Receipt printing
  image_picker: ^1.0.4       # Image handling
  permission_handler: ^11.0.1 # Permissions
```

## 🎯 Roadmap & Future Features

### Phase 1 (Current) ✅
- [x] Basic POS functionality
- [x] Product management
- [x] Transaction history
- [x] User authentication
- [x] Basic reporting

### Phase 2 (Planned) 🔄
- [ ] Barcode scanner integration
- [ ] Receipt printing
- [ ] Advanced analytics
- [ ] Multi-user support
- [ ] Offline capability

### Phase 3 (Future) 📋
- [ ] Payment gateway integration
- [ ] Cloud synchronization
- [ ] Advanced inventory management
- [ ] Customer management
- [ ] Loyalty program

## 🏗 Database Schema

### Users Table
```sql
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  role TEXT NOT NULL,
  profile_image TEXT,
  created_at TEXT NOT NULL,
  last_login TEXT,
  is_active INTEGER NOT NULL DEFAULT 1
);
```

### Products Table
```sql
CREATE TABLE products (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  price REAL NOT NULL,
  sku TEXT UNIQUE,
  barcode TEXT UNIQUE,
  stock INTEGER NOT NULL DEFAULT 0,
  min_stock INTEGER NOT NULL DEFAULT 0,
  category TEXT,
  image_url TEXT,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
```

### Transactions Table
```sql
CREATE TABLE transactions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  subtotal REAL NOT NULL,
  tax REAL NOT NULL DEFAULT 0,
  discount REAL NOT NULL DEFAULT 0,
  total REAL NOT NULL,
  payment_method TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  created_at TEXT NOT NULL,
  notes TEXT,
  customer_name TEXT,
  customer_phone TEXT,
  FOREIGN KEY (user_id) REFERENCES users (id)
);
```

## 🤝 Contributing

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Alek** - Proyek Skripsi
- Email: [your-email@example.com]
- GitHub: [@yourusername]

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Provider package for state management
- All open source contributors

---

**Note**: Aplikasi ini dikembangkan untuk keperluan akademik (proyek skripsi) dan dapat dikembangkan lebih lanjut untuk penggunaan komersial.
