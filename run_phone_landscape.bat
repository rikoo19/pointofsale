@echo off
echo Starting Medium Phone in Landscape Mode...
echo.

set ANDROID_SDK_ROOT=C:\Users\Riko\AppData\Local\Android\sdk
set EMULATOR=%ANDROID_SDK_ROOT%\emulator\emulator.exe

REM Start emulator in landscape mode
start "" "%EMULATOR%" -avd Medium_Phone_API_36.1 -gpu host -skin 1920x1080

echo.
echo Emulator starting in landscape mode...
echo Wait for it to fully boot, then run: flutter run
pause
