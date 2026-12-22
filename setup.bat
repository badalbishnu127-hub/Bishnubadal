@echo off
REM NetBlock - Android app banaune ra phone ma install garne
cd /d "%~dp0"

where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter bhetiyena. Rolling Reels banaune bela ko Flutter install chha bhane PC restart garnus.
  pause
  exit /b 1
)

if not exist app\pubspec.yaml (
  echo [1/3] Naya Flutter project banaudai...
  call flutter create --org com.netblock --project-name netblock --platforms android,ios app
  if errorlevel 1 (
    pause
    exit /b 1
  )
)

echo [2/3] NetBlock ko code halndai...
xcopy /E /Y /I /Q overlay app >nul
powershell -NoProfile -Command "(Get-Content app\android\app\build.gradle.kts) -replace 'minSdk = flutter.minSdkVersion','minSdk = 24' | Set-Content app\android\app\build.gradle.kts"

cd app
call flutter pub get
call dart run flutter_launcher_icons

echo.
echo [3/3] Android phone USB le jodnus (USB debugging ON hunu parchha)...
call flutter run --release
pause
