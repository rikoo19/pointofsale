# Migration Guide: Data Per User

## ⚠️ PENTING - BACA INI DULU!

Perubahan ini akan membuat **SEMUA DATA TERPISAH PER USER**. Setiap user akan memiliki:
- Products sendiri
- Categories sendiri  
- Ingredients sendiri
- Transactions sendiri

## 📋 Yang Sudah Selesai:

### ✅ Step 1-3: Models Updated
- ✅ Product model: field `userId` ditambahkan
- ✅ Category model: field `userId` ditambahkan
- ✅ Ingredient model: field `userId` ditambahkan
- ✅ Transaction model: sudah punya `userId` (sudah ada sebelumnya)

## 🚧 Yang Masih Perlu Dilakukan:

### Step 4: Update Database Schema
File: `lib/core/services/database_service.dart`

Tambahkan kolom `user_id` ke tabel:
- `products` table
- `categories` table
- `ingredients` table

Update database version dari 5 ke 6 dan tambahkan migration.

### Step 5: Update Providers
File yang perlu diupdate:
- `lib/core/providers/product_provider.dart` - filter by userId
- `lib/core/providers/category_provider.dart` - filter by userId
- `lib/core/providers/ingredient_provider.dart` - filter by userId
- `lib/core/providers/inventory_activity_provider.dart` - filter by userId

### Step 6: Update Screens
File yang perlu diupdate untuk pass userId saat create:
- `lib/features/products/screens/add_product_screen.dart`
- `lib/features/categories/screens/categories_screen.dart`
- `lib/features/inventory/screens/add_ingredient_screen.dart`

## 🔧 Cara Implementasi:

### Option A: Uninstall & Fresh Install (RECOMMENDED)
```bash
# 1. Uninstall app dari emulator
flutter clean

# 2. Install ulang
flutter run -d emulator-5554
```

### Option B: Manual Migration (Advanced)
Jika ingin keep existing data, perlu:
1. Backup database
2. Add migration script
3. Update semua existing data dengan user_id default

## ⚡ Quick Fix untuk Testing:

Jika ingin test cepat tanpa implementasi penuh:
1. Uninstall app
2. Install ulang
3. Buat user baru
4. Test bahwa data tidak tercampur

## 📝 Notes:

- Data lama akan hilang setelah uninstall
- Setiap user perlu setup products/categories dari awal
- Transactions sudah terpisah per user (sudah fix sebelumnya)

## 🎯 Status Saat Ini:

Models: ✅ DONE (Product, Category, Ingredient sudah punya userId)
Database: ⏳ PENDING (perlu migration)
Providers: ⏳ PENDING (perlu filter by userId)
Screens: ⏳ PENDING (perlu pass userId saat create)

---

**Apakah Anda ingin saya lanjutkan implementasi lengkap sekarang?**
Atau Anda prefer uninstall & fresh install untuk testing dulu?
