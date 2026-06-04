@echo off
echo Creating Medium Tablet Emulator...
echo.

set ANDROID_SDK_ROOT=C:\Users\Riko\AppData\Local\Android\sdk
set AVDMANAGER=%ANDROID_SDK_ROOT%\cmdline-tools\latest\bin\avdmanager.bat

REM Create tablet AVD
echo Creating AVD...
call "%AVDMANAGER%" create avd -n Medium_Tablet_10 -k "system-images;android-33;google_apis;x86_64" -d "pixel_tablet"

echo.
echo Tablet emulator created successfully!
echo Run with: flutter emulators --launch Medium_Tablet_10
pause
