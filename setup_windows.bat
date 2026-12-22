@echo off
REM NetBlock - Windows computer ko software banaune ra chalaune
cd /d "%~dp0"

where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter bhetiyena.
  pause
  exit /b 1
)

if not exist app_windows\pubspec.yaml (
  echo [1/4] Naya Windows project banaudai...
  call flutter create --org com.netblock --project-name netblock --platforms windows app_windows
  if errorlevel 1 (
    pause
    exit /b 1
  )
)

echo [2/4] NetBlock ko code halndai...
xcopy /E /Y /I /Q overlay\lib app_windows\lib >nul
xcopy /E /Y /I /Q overlay\assets app_windows\assets >nul
copy /Y tools\pubspec_windows.yaml app_windows\pubspec.yaml >nul
copy /Y app_windows\lib\main_windows.dart app_windows\lib\main.dart >nul
del /Q app_windows\lib\photo_page.dart app_windows\lib\auth.dart app_windows\lib\account_page.dart app_windows\lib\firebase_config.dart app_windows\lib\ios_page.dart app_windows\lib\main_windows.dart 2>nul

cd app_windows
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
