@echo off
REM NetBlock - Windows computer ko software banaune ra chalaune
cd /d "%~dp0"

where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter bhetiyena.
  pause
  exit /b 1
)

if not exist app\pubspec.yaml (
  echo [1/4] Naya Flutter project banaudai...
  call flutter create --org com.netblock --project-name netblock --platforms android,ios,windows app
) else (
  echo [1/4] Windows support thapdai...
  cd app
  call flutter create --org com.netblock --project-name netblock --platforms windows,ios .
  cd ..
)

echo [2/4] NetBlock ko code halndai...
xcopy /E /Y /I /Q overlay app >nul
powershell -NoProfile -Command "(Get-Content app\android\app\build.gradle.kts) -replace 'minSdk = flutter.minSdkVersion','minSdk = 24' | Set-Content app\android\app\build.gradle.kts"

cd app
echo [3/4] Package haru install gardai...
call flutter pub get
call dart run flutter_launcher_icons

echo [4/4] Windows software build gardai (pahilo choti 5-10 minute lagna sakchha)...
call flutter build windows --release
if errorlevel 1 (
  echo.
  echo Build fail bhayo. Visual Studio ma "Desktop development with C++" install chha ki chhaina check garnus.
  pause
  exit /b 1
)

echo.
echo Tayar bhayo! NetBlock khuldai chha...
start "" "build\windows\x64\runner\Release\netblock.exe"
pause
