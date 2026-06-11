@echo off
echo Building AkenPro Cards Release APK...
flutter pub get
flutter build apk --release
echo.
echo APK location: build\app\outputs\flutter-apk\app-release.apk
pause
