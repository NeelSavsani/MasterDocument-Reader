
@echo off
title Flutter Release APK Builder

set "SOUND=%~dp0sounds"

echo ========================================
echo       FLUTTER RELEASE APK BUILDER
echo ========================================
echo.

echo [1/3] Cleaning Flutter project...
call flutter clean

if errorlevel 1 goto error

echo SUCCESS: Flutter clean completed!
call :playSound success.mp3

echo.
echo [2/3] Getting Flutter dependencies...
call flutter pub get

if errorlevel 1 goto error

echo SUCCESS: Dependencies installed!
call :playSound success.mp3

echo.
echo [3/3] Building Release APK...
call flutter build apk --release

if errorlevel 1 goto error

echo.
echo ========================================
echo       BUILD COMPLETED SUCCESSFULLY!
echo ========================================

call :playSound success.mp3

echo.
echo APK Location:
echo build\app\outputs\flutter-apk\app-release.apk

pause
exit /b 0

:error
echo.
echo ========================================
echo       BUILD FAILED!
echo ========================================

call :playSound fail.mp3

pause
exit /b 1

:playSound
powershell -NoProfile -Command "$p = New-Object -ComObject WMPlayer.OCX; $p.settings.autoStart = $true; $p.URL = '%SOUND%\%~1'; while ($p.playState -ne 3 -and $p.playState -ne 8) { Start-Sleep -Milliseconds 100 }; while ($p.playState -eq 3) { Start-Sleep -Milliseconds 100 }; $p.close()"
exit /b
