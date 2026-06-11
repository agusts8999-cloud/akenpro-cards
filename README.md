# AkenPro Cards

**Program Pikiran, Bangun Kemakmuran, Wujudkan Tujuan.**

AkenPro Cards adalah aplikasi Android premium untuk Goal Card, Affirmation Card, Vision Board, Prosperity Journal, dan Personal Development — terinspirasi metode Goal Card dan Success Conditioning.

## Spesifikasi

| Item | Value |
|------|-------|
| Package Name | `com.akenpro.cards` |
| Database | `akenpro_cards_db` (SQLite) |
| Framework | Flutter Stable |
| Min Android | API 26 (Android 8) |
| Architecture | Clean Architecture + Repository Pattern |
| State Management | Riverpod |

## Fitur

- **Dashboard** — Greeting, daily quote, streak, goal utama, prosperity score, quick actions
- **Goal Card** — CRUD, kategori, favorite, read counter, fullscreen + auto-scroll
- **Affirmation Cards** — CRUD, search, filter, random mode, fullscreen swipe
- **Vision Board** — Upload gambar, gallery, fullscreen, slideshow, drag-and-drop
- **Prosperity Journal** — Syukur, peluang, pembelajaran, fokus besok
- **Audio Affirmation** — Record, import MP3, loop, background playback, sleep timer
- **Text To Speech** — Bahasa Indonesia & English
- **Reminder Center** — Default 06:00, 12:00, 18:00, 22:00
- **Prosperity Mode** — Afirmasi otomatis setiap 15/30/60 menit
- **Statistics** — Grafik daily/weekly/monthly, success score, level
- **Android Widget** — Goal utama, progress, countdown
- **App Lock** — PIN + biometric authentication

## Gamification

| Aktivitas | Poin |
|-----------|------|
| Goal Read | 10 |
| Affirmation Read | 5 |
| Journal Entry | 15 |
| Audio Session | 10 |

Level: Bronze → Silver → Gold → Platinum → Diamond → Master

## Theme & Branding

Luxury Black Gold — Primary `#D4AF37`, Accent `#FFD700`, Background `#0A0A0A`

Logo source: `assets/images/logo.png` — digunakan untuk launcher icon, splash screen, favicon web, widget, dan shortcut Android.

Regenerate icons setelah mengganti logo:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Struktur Project

```
lib/
  core/           # theme, database, routes, services, widgets, providers
  features/       # dashboard, goal_card, affirmation, vision_board, journal, audio, statistics, settings
  presentation/   # main shell navigation
```

## Menjalankan

```bash
flutter pub get
flutter run
```

## Build APK Release

```bash
flutter build apk --release
```

Atau jalankan `build_apk.bat` di Windows.

APK output: `build/app/outputs/flutter-apk/app-release.apk`

## Database Seed

Saat first launch, aplikasi otomatis mengisi:
- 30 kartu afirmasi default (Kemakmuran, Tujuan Bisnis, Identitas Diri)
- 1 Goal Card "Visi Utama AkenPro" (favorite)
- 4 reminder default
- Statistik awal

## Premium Features V2 (Coming Soon)

- Cloud Sync, Google Drive Backup
- AI Goal Coach, AI Journal Analysis
- Export PDF, Multi Device Sync

## Lisensi

Proprietary — AkenPro
