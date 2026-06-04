@echo off
echo ========================================
echo   Reset Database - POS Mobile App
echo ========================================
echo.
echo WARNING: This will delete all data!
echo Press Ctrl+C to cancel, or
pause

echo.
echo Uninstalling app from emulator...
adb uninstall com.example.pos_mobile_app

echo.
echo Cleaning build...
flutter clean

echo.
echo Getting dependencies...
flutter pub get

echo.
echo Database will be recreated on next app launch
echo.
echo Done! Now run: flutter run -d emulator-5554
pause
