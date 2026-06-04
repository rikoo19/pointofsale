# 📱 Struktur Aplikasi POS Mobile (Android Only)

## ✅ Migrasi Selesai: Web → Mobile-Only

Aplikasi telah dikonversi dari **Dual Database (Web + Mobile)** menjadi **Mobile-Only dengan SQLite**.

---

## 🗂️ Struktur Folder

```
lib/
├── core/                          # ⚙️ BACKEND - Logic & Data
│   ├── models/                    # Data Models
│   │   ├── user.dart
│   │   ├── product.dart
│   │   ├── ingredient.dart
│   │   ├── category.dart
│   │   ├── transaction.dart
│   │   └── transaction_item.dart
│   │
│   ├── services/                  # Database & Services
│   │   └── database_service.dart  # SQLite Database (Mobile Only)
│   │
│   ├── providers/                 # State Management
│   │   ├── auth_provider.dart
│   │   ├── product_provider.dart
│   │   ├── ingredient_provider.dart
│   │   ├── category_provider.dart
│   │   ├── transaction_provider.dart
│   │   └── settings_provider.dart
│   │
│   ├── routes/                    # Navigation
│   │   └── app_router.dart
│   │
│   └── theme/                     # App Theme
│       └── app_theme.dart
│
└── features/                      # 🎨 FRONTEND - UI Screens
    ├── auth/                      # 🔐 Authentication
    │   └── screens/
    │       ├── login_screen.dart
    │       └── register_screen.dart
    │
    ├── dashboard/                 # 🏠 Dashboard
    │   └── screens/
    │       └── dashboard_screen.dart
    │
    ├── pos/                       # 💰 Point of Sale (Kasir)
    │   └── screens/
    │       └── moka_pos_screen.dart
    │
    ├── products/                  # 📦 Product Management
    │   └── screens/
    │       ├── products_screen.dart
    │       └── add_product_screen.dart
    │
    ├── inventory/                 # 📊 Inventory Bahan Baku
    │   └── screens/
    │       ├── inventory_screen.dart
    │       └── add_ingredient_screen.dart
    │
    └── reports/                   # 📈 Reports & Analytics
        └── screens/
            ├── reports_screen.dart
            └── daily_report_screen.dart
```

---

## 🎯 3 Fitur Utama (Untuk Skripsi)

### 1. **Manajemen Kasir/Transaksi Penjualan**
📍 `lib/features/pos/screens/moka_pos_screen.dart`
- Sistem kasir untuk memproses transaksi
- Pencatatan penjualan
- Metode pembayaran (Cash, QRIS, Debit/Credit)
- Cetak struk

### 2. **Manajemen Stok (Inventory) Bahan Baku**
📍 `lib/features/inventory/screens/`
- Tracking stok bahan baku
- Input/output inventory
- Alert stok menipis
- Pengelolaan produk

### 3. **Pembuatan Laporan Penjualan Harian**
📍 `lib/features/reports/screens/`
- Laporan transaksi harian
- Rekap penjualan
- Analisis performa

---

## 🗄️ Database: SQLite (Mobile Only)

### Tables:
1. **users** - User authentication
2. **products** - Product catalog
3. **ingredients** - Raw materials inventory
4. **categories** - Product categories
5. **transactions** - Sales transactions
6. **transaction_items** - Transaction details

### Location:
- Android: `/data/data/com.yourapp.pos_mobile_app/databases/pos_database.db`
- Database file akan dibuat otomatis saat aplikasi pertama kali dijalankan

---

## 🧪 Testing di Android Emulator

### Step 1: Setup Android Studio
1. Download Android Studio: https://developer.android.com/studio
2. Install dengan **Standard Installation**
3. Buka **AVD Manager** (Tools → AVD Manager)
4. Create Virtual Device:
   - Device: Pixel 5
   - System Image: API Level 30 (Android 11)
5. Start Emulator

### Step 2: Jalankan Aplikasi
```bash
# Cek device tersedia
flutter devices

# Jalankan di emulator
flutter run

# Build APK Release
flutter build apk --release
```

### Step 3: Lokasi APK
```
build/app/outputs/flutter-apk/app-release.apk
```

---

## 📦 Dependencies Utama

```yaml
# State Management
provider: ^6.1.1

# Database
sqflite: ^2.3.0           # SQLite untuk mobile
shared_preferences: ^2.2.2 # Local storage

# Navigation
go_router: ^12.1.3

# UI
cupertino_icons: ^1.0.6
flutter_svg: ^2.0.9

# Barcode Scanner
mobile_scanner: ^3.5.2

# PDF Generation
pdf: ^3.10.7
printing: ^5.11.1

# Image Picker
image_picker: ^1.0.4
```

---

## 🔄 Changelog: Web → Mobile Migration

### ✅ Yang Sudah Dihapus:
- ❌ `hive` & `hive_flutter` packages
- ❌ `lib/core/services/hive_service.dart`
- ❌ `web/` folder
- ❌ Semua `if (kIsWeb)` checks di providers
- ❌ Semua `HiveService` references

### ✅ Yang Sekarang Digunakan:
- ✅ **SQLite** untuk semua data storage
- ✅ **Mobile-only** codebase
- ✅ Lebih simple dan maintainable
- ✅ Siap untuk Android deployment

---

## 🚀 Next Steps

1. **Install Android Studio** (jika belum)
2. **Setup AVD Emulator**
3. **Test aplikasi di emulator**
4. **Build APK untuk testing di device fisik**
5. **Deploy ke Google Play Store** (opsional)

---

## 📝 Catatan untuk Skripsi

### Teknologi Stack:
- **Framework**: Flutter 3.35.6
- **Language**: Dart
- **Database**: SQLite
- **State Management**: Provider
- **Architecture**: Clean Architecture (Feature-based)

### Keunggulan Aplikasi:
1. **Offline-First**: Tidak perlu internet untuk operasional
2. **Fast Performance**: SQLite sangat cepat untuk transaksi lokal
3. **Reliable**: Data tersimpan aman di device
4. **User-Friendly**: UI modern dan mudah digunakan

---

**Dibuat**: 19 Oktober 2025  
**Platform**: Android (Mobile-Only)  
**Database**: SQLite
