
@echo off
title Flutter Release APK Builder

echo ========================================
echo       FLUTTER RELEASE APK BUILDER
echo ========================================
echo.

echo [1/3] Cleaning Flutter project...
call flutter clean

if errorlevel 1 goto error

echo.
echo [2/3] Getting Flutter dependencies...
call flutter pub get

if errorlevel 1 goto error

echo.
echo [3/3] Building Release APK...
call flutter build apk --release

if errorlevel 1 goto error

echo.
echo ========================================
echo       BUILD COMPLETED SUCCESSFULLY!
echo ========================================
echo.
echo APK Location:
echo build\app\outputs\flutter-apk\app-release.apk
echo.

pause
exit /b 0

:error
echo.
echo ========================================
echo       BUILD FAILED!
echo       Please check the error above.
echo ========================================
pause
exit /b 1
