import 'package:akenpro_cards/core/constants/app_constants.dart';

/// Current database schema (no version migrations — fresh create only).
abstract final class Migrations {
  static const String createUsers = '''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
  ''';

  static const String createGoals = '''
    CREATE TABLE goals (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      content TEXT NOT NULL,
      category TEXT NOT NULL,
      target_amount REAL DEFAULT 0,
      target_date TEXT,
      is_favorite INTEGER DEFAULT 0,
      read_count INTEGER DEFAULT 0,
      why_important TEXT,
      benefits TEXT,
      beneficiaries TEXT,
      obstacles TEXT,
      first_action TEXT,
      commitment INTEGER DEFAULT 5,
      smart_score INTEGER DEFAULT 0,
      wizard_area TEXT,
      today_action TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''';

  static const String createContentPacks = '''
    CREATE TABLE content_packs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT,
      slug TEXT,
      created_at TEXT NOT NULL
    )
  ''';

  static const String createAffirmations = '''
    CREATE TABLE affirmation_cards (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title_id TEXT NOT NULL,
      title_en TEXT NOT NULL DEFAULT '',
      content_id TEXT NOT NULL,
      content_en TEXT NOT NULL DEFAULT '',
      category TEXT NOT NULL,
      pack_id INTEGER,
      is_default INTEGER DEFAULT 0,
      is_favorite INTEGER DEFAULT 0,
      read_count INTEGER DEFAULT 0,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (pack_id) REFERENCES content_packs(id)
    )
  ''';

  static const String createVisionBoard = '''
    CREATE TABLE vision_board (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      image_path TEXT NOT NULL,
      description TEXT,
      sort_order INTEGER DEFAULT 0,
      created_at TEXT NOT NULL
    )
  ''';

  static const String createJournal = '''
    CREATE TABLE journal (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      gratitude TEXT NOT NULL,
      opportunity TEXT NOT NULL,
      lesson TEXT NOT NULL,
      tomorrow_focus TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
  ''';

  static const String createAudioFiles = '''
    CREATE TABLE audio_files (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      file_path TEXT NOT NULL,
      duration INTEGER DEFAULT 0,
      created_at TEXT NOT NULL
    )
  ''';

  static const String createSchedules = '''
    CREATE TABLE schedules (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      reminder_time TEXT NOT NULL,
      enabled INTEGER DEFAULT 1,
      created_at TEXT NOT NULL
    )
  ''';

  static const String createStatistics = '''
    CREATE TABLE statistics (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      metric TEXT NOT NULL UNIQUE,
      value REAL NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL
    )
  ''';

  static const String createActivityLog = '''
    CREATE TABLE activity_log (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      activity_type TEXT NOT NULL,
      points INTEGER DEFAULT 0,
      duration_seconds INTEGER DEFAULT 0,
      created_at TEXT NOT NULL
    )
  ''';

  static const String createMediaLibrary = '''
    CREATE TABLE media_library (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      description TEXT,
      category TEXT NOT NULL,
      media_type TEXT NOT NULL,
      file_path TEXT,
      youtube_url TEXT,
      youtube_video_id TEXT,
      channel_name TEXT,
      thumbnail TEXT,
      duration INTEGER DEFAULT 0,
      playback_position INTEGER DEFAULT 0,
      is_favorite INTEGER DEFAULT 0,
      created_at TEXT NOT NULL
    )
  ''';

  static const String createPlaylists = '''
    CREATE TABLE playlists (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT,
      created_at TEXT NOT NULL
    )
  ''';

  static const String createPlaylistItems = '''
    CREATE TABLE playlist_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      playlist_id INTEGER NOT NULL,
      media_id INTEGER NOT NULL,
      sort_order INTEGER DEFAULT 0,
      FOREIGN KEY (playlist_id) REFERENCES playlists(id) ON DELETE CASCADE,
      FOREIGN KEY (media_id) REFERENCES media_library(id) ON DELETE CASCADE
    )
  ''';

  static List<String> get all => [
        createUsers,
        createGoals,
        createContentPacks,
        createAffirmations,
        createVisionBoard,
        createJournal,
        createAudioFiles,
        createSchedules,
        createStatistics,
        createActivityLog,
        createMediaLibrary,
        createPlaylists,
        createPlaylistItems,
      ];

  static Future<void> seedDefaultPlaylists(dynamic db) async {
    final now = DateTime.now().toIso8601String();
    for (final name in AppConstants.defaultPlaylistNames) {
      await db.insert('playlists', {
        'name': name,
        'description': null,
        'created_at': now,
      });
    }
  }
}
