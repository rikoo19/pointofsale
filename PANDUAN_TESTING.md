# 🧪 Panduan Testing Aplikasi POS di Android Emulator

## ⚡ Quick Start (5 Langkah Mudah)

### 1️⃣ Install Android Studio
Download: https://developer.android.com/studio

**Instalasi:**
- Pilih **Standard Installation**
- Tunggu download SDK selesai (~2-3 GB)
- Restart computer jika diminta

### 2️⃣ Setup Android Virtual Device (AVD)

Buka Android Studio → **Tools → AVD Manager** → **Create Device**

**Recommended Config:**
- **Device**: Pixel 5
- **System Image**: API 30 (Android 11) - Download jika belum ada
- **RAM**: 2048 MB
- **Storage**: 2048 MB

Klik **Finish** → **Start** emulator (▶️ icon)

### 3️⃣ Verifikasi Flutter Setup

Buka terminal/command prompt:

```bash
flutter doctor
```

**Harus muncul:**
```
[√] Flutter
[√] Android toolchain
[√] Chrome - develop for the web
[√] Android Studio
```

### 4️⃣ Cek Device Tersedia

```bash
cd "d:\backup\Point Of Sale"
flutter devices
```

**Output yang diharapkan:**
```
Android SDK built for x86 (emulator-5554) • emulator-5554 • android-x86 • Android 11 (API 30)
```

### 5️⃣ Jalankan Aplikasi

```bash
flutter run
```

**Atau pilih device spesifik:**
```bash
flutter run -d emulator-5554
```

---

## 📱 Testing Checklist

### ✅ Authentication
- [ ] Register akun baru
- [ ] Login dengan email & password
- [ ] Logout

### ✅ Products
- [ ] Tambah produk baru
- [ ] Edit produk
- [ ] Hapus produk
- [ ] Cari produk

### ✅ Inventory (Bahan Baku)
- [ ] Tambah bahan baku
- [ ] Tambah/kurangi stok
- [ ] Alert stok menipis
- [ ] Hapus bahan baku

### ✅ Point of Sale (Kasir)
- [ ] Tambah produk ke keranjang
- [ ] Pilih metode pembayaran
- [ ] Proses transaksi
- [ ] Cetak struk (jika ada printer)

### ✅ Reports
- [ ] Lihat laporan harian
- [ ] Filter berdasarkan tanggal
- [ ] Export data (jika ada fitur)

---

## 🐛 Troubleshooting

### Problem: Emulator tidak muncul di `flutter devices`

**Solution:**
```bash
# Start emulator manually
flutter emulators
flutter emulators --launch <emulator_id>

# Atau dari Android Studio: AVD Manager → Start
```

### Problem: Database error saat pertama kali run

**Solution:**
- Uninstall app dari emulator
- Jalankan lagi `flutter run`
- Database akan dibuat ulang otomatis

### Problem: "Gradle build failed"

**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Problem: Aplikasi crash saat buka

**Solution:**
Cek logcat di Android Studio:
- **View → Tool Windows → Logcat**
- Cari error message
- Screenshot dan laporkan error

---

## 🏗️ Build APK untuk Testing di HP Fisik

### Debug APK (untuk testing):
```bash
flutter build apk --debug
```

### Release APK (untuk distribusi):
```bash
flutter build apk --release
```

### Lokasi APK:
```
build/app/outputs/flutter-apk/app-release.apk
```

### Install di HP:
1. Copy APK ke HP via USB/WhatsApp
2. Buka file APK
3. Allow install from unknown sources
4. Install

---

## 📊 Performance Testing

### Check app size:
```bash
flutter build apk --analyze-size
```

### Profile mode (untuk test performance):
```bash
flutter run --profile
```

### Measure startup time:
```bash
flutter run --trace-startup --profile
```

---

## 🔥 Hot Reload & Debug

Saat aplikasi berjalan di emulator:

- **r** = Hot reload (reload code tanpa restart app)
- **R** = Hot restart (restart app dari awal)
- **h** = Help (lihat semua command)
- **q** = Quit (stop app)
- **d** = Detach (app tetap jalan tapi terminal terputus)
- **c** = Clear console

---

## 📸 Screenshot & Recording

### Dari Emulator:
- **Screenshot**: Klik icon camera di emulator toolbar
- **Recording**: Klik icon record di emulator toolbar

### Dari Command Line:
```bash
# Screenshot
adb shell screencap /sdcard/screenshot.png
adb pull /sdcard/screenshot.png

# Screen recording (max 3 minutes)
adb shell screenrecord /sdcard/demo.mp4
# Press Ctrl+C to stop
adb pull /sdcard/demo.mp4
```

---

## ✅ Ready for Testing!

Sekarang aplikasi siap ditest di Android emulator. Jika ada error atau pertanyaan, screenshot error message dan laporkan!

**Good luck! 🚀**
