abstract final class AppConstants {
  static const String appName = 'AkenPro Cards';
  static const String logoAsset = 'assets/images/logo.png';
  static const String tagline =
      'Program Pikiran, Bangun Kemakmuran, Wujudkan Tujuan.';
  static const String dbName = 'akenpro_cards_db';
  static const int dbVersion = 1;
  static const String seedDoneKey = 'seed_done';
  static const String pinHashKey = 'app_lock_pin_hash';
  static const String lockEnabledKey = 'app_lock_enabled';
  static const String biometricEnabledKey = 'biometric_enabled';
  static const String prosperityModeKey = 'prosperity_mode_enabled';
  static const String prosperityIntervalKey = 'prosperity_interval_minutes';
  static const String ttsLanguageKey = 'tts_language';

  static const int scoreGoalRead = 10;
  static const int scoreAffirmationRead = 5;
  static const int scoreJournalEntry = 15;
  static const int scoreAudioSession = 10;

  static const List<String> goalCategories = [
    'Personal',
    'Business',
    'Financial',
    'Health',
    'Family',
    'Spiritual',
  ];

  static const List<String> affirmationCategories = [
    'Kemakmuran',
    'Tujuan Bisnis',
    'Identitas Diri',
    'Leadership',
    'Spiritual',
    'Health',
  ];

  static const List<int> levelThresholds = [
    0,
    100,
    300,
    600,
    1000,
    2000,
    5000,
  ];

  static const List<String> levelNames = [
    'Bronze',
    'Silver',
    'Gold',
    'Platinum',
    'Diamond',
    'Master',
  ];
}
