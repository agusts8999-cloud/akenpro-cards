abstract final class AppConstants {
  static const String appName = 'AkenPro Cards';
  static const String logoAsset = 'assets/images/logo.png';
  static const String tagline =
      'Program Pikiran, Bangun Kemakmuran, Wujudkan Tujuan.';
  static const String dbName = 'akenpro_cards_v2.db';
  static const int dbVersion = 1;
  static const int dbStorageGeneration = 2;
  static const String dbStorageGenerationKey = 'db_storage_generation';
  static const String dbEncryptionKey = 'db_encryption_key_v2';
  static const List<String> legacyDbFileNames = [
    'akenpro_cards_db',
    'akenpro_cards_store.db',
  ];
  static const String onboardingDoneKey = 'onboarding_done';
  static const String localeKey = 'app_locale';
  static const String userNameKey = 'user_name';
  static const String disclaimerAcceptedKey = 'disclaimer_accepted';
  static const String lockEnabledKey = 'app_lock_enabled';
  static const String lockModeKey = 'app_lock_mode';
  static const String biometricEnabledKey = 'biometric_enabled';
  static const String privacyModeKey = 'privacy_mode_enabled';
  static const String prosperityModeKey = 'prosperity_mode_enabled';
  static const String prosperityIntervalKey = 'prosperity_interval_minutes';
  static const String miracleModeKey = 'miracle_mode_enabled';
  static const String miracleFrequencyKey = 'miracle_frequency';
  static const String focusModeKey = 'focus_mode_enabled';
  static const String smartReminderKey = 'smart_reminder_enabled';
  static const String vibrationPatternKey = 'vibration_pattern';
  static const String premiumTierKey = 'premium_tier';
  static const String devPremiumKey = 'dev_premium_enabled';
  static const String ttsLanguageKey = 'tts_language';
  static const String mediaReminderKey = 'media_reminder_enabled';
  static const String nightReprogrammingKey = 'night_reprogramming_enabled';

  static const String priorityChannelId = 'akenpro_priority';
  static const String goalChannelId = 'goal_reminders';
  static const String prosperityChannelId = 'prosperity_mode';
  static const String miracleChannelId = 'miracle_mode';
  static const String mediaChannelId = 'media_reminders';

  static const int scoreGoalRead = 10;
  static const int scoreAffirmationRead = 5;
  static const int scoreJournalEntry = 15;
  static const int scoreAudioSession = 10;
  static const int scoreMediaSession = 8;

  static const int freeGoalLimit = 3;
  static const int freeVisionLimit = 1;
  static const int freeDefaultCardLimit = 40;
  static const int freeMediaLimit = 10;

  static const List<String> affirmationCategoryIds = [
    'PROSPERITY',
    'BUSINESS',
    'IDENTITY',
    'LEADERSHIP',
    'SPIRITUAL',
    'HEALTH',
    'MIRACLE',
  ];

  static const List<String> goalCategories = [
    'Personal',
    'Business',
    'Financial',
    'Health',
    'Family',
    'Spiritual',
  ];

  static const List<String> mediaCategories = [
    'Motivation',
    'Business',
    'Wealth',
    'Leadership',
    'Spiritual',
    'Miracle',
    'Sales',
    'Mindset',
    'Health',
    'Goal Setting',
    'Success Stories',
  ];

  static const List<String> mediaTypes = ['youtube', 'audio', 'video', 'pdf'];

  static const List<String> wizardAreas = [
    'Finansial',
    'Bisnis',
    'Karier',
    'Kesehatan',
    'Keluarga',
    'Spiritual',
    'Pendidikan',
  ];

  static const List<String> wizardTimeframes = [
    '3 bulan',
    '6 bulan',
    '1 tahun',
    '3 tahun',
    '5 tahun',
    'Custom',
  ];

  static const List<String> defaultPlaylistNames = [
    'Morning Motivation',
    'Night Reprogramming',
    'Business Growth',
    'Miracle & Faith',
    'Financial Freedom',
  ];

  static const List<String> audioExtensions = ['.mp3', '.aac', '.m4a', '.wav'];
  static const List<String> videoExtensions = ['.mp4', '.mkv', '.mov', '.webm'];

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

  static const bool isDevMode =
      bool.fromEnvironment('DEV_MODE', defaultValue: false);
}

enum LockMode {
  none,
  startup,
  idle1Min,
  idle5Min,
  resume,
}

enum VibrationPattern {
  short,
  medium,
  strong,
  custom,
}

enum PremiumTier {
  free,
  premium,
}
