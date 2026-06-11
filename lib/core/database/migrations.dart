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
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''';

  static const String createAffirmations = '''
    CREATE TABLE affirmation_cards (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      content TEXT NOT NULL,
      category TEXT NOT NULL,
      is_default INTEGER DEFAULT 0,
      is_favorite INTEGER DEFAULT 0,
      read_count INTEGER DEFAULT 0,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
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

  static const String createContentPacks = '''
    CREATE TABLE content_packs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT,
      created_at TEXT NOT NULL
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

  static List<String> get all => [
        createUsers,
        createGoals,
        createAffirmations,
        createVisionBoard,
        createJournal,
        createAudioFiles,
        createSchedules,
        createStatistics,
        createContentPacks,
        createActivityLog,
      ];
}
