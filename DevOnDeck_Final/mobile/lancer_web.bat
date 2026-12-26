@echo off
cd /d "%~dp0"

if not exist "pubspec.yaml" (
  echo Dossier Flutter incorrect. Le fichier pubspec.yaml est introuvable.
  pause
  exit /b 1
)

call flutter pub get
if errorlevel 1 (
  echo Impossible de recuperer les dependances Flutter.
  pause
  exit /b 1
)

rem Le backend Spring Boot doit tourner sur http://localhost:8081
call flutter run -d chrome -t lib/main.dart --dart-define=API_BASE_URL=http://localhost:8081

pause
