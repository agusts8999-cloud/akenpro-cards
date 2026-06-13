import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appName.
  ///
  /// In id, this message translates to:
  /// **'AkenPro Cards'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In id, this message translates to:
  /// **'Program Pikiran, Bangun Kemakmuran, Wujudkan Tujuan.'**
  String get tagline;

  /// No description provided for @dashboard.
  ///
  /// In id, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @goalCard.
  ///
  /// In id, this message translates to:
  /// **'Goal Card'**
  String get goalCard;

  /// No description provided for @goals.
  ///
  /// In id, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @affirmation.
  ///
  /// In id, this message translates to:
  /// **'Afirmasi'**
  String get affirmation;

  /// No description provided for @affirmationCards.
  ///
  /// In id, this message translates to:
  /// **'Kartu Afirmasi'**
  String get affirmationCards;

  /// No description provided for @visionBoard.
  ///
  /// In id, this message translates to:
  /// **'Vision Board'**
  String get visionBoard;

  /// No description provided for @journal.
  ///
  /// In id, this message translates to:
  /// **'Jurnal'**
  String get journal;

  /// No description provided for @statistics.
  ///
  /// In id, this message translates to:
  /// **'Statistik'**
  String get statistics;

  /// No description provided for @settings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settings;

  /// No description provided for @notifications.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get notifications;

  /// No description provided for @reminder.
  ///
  /// In id, this message translates to:
  /// **'Pengingat'**
  String get reminder;

  /// No description provided for @audio.
  ///
  /// In id, this message translates to:
  /// **'Audio'**
  String get audio;

  /// No description provided for @save.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In id, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get add;

  /// No description provided for @close.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get close;

  /// No description provided for @continueBtn.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get continueBtn;

  /// No description provided for @finish.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get finish;

  /// No description provided for @back.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get back;

  /// No description provided for @all.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get all;

  /// No description provided for @favorite.
  ///
  /// In id, this message translates to:
  /// **'Favorit'**
  String get favorite;

  /// No description provided for @search.
  ///
  /// In id, this message translates to:
  /// **'Cari'**
  String get search;

  /// No description provided for @searchAffirmation.
  ///
  /// In id, this message translates to:
  /// **'Cari afirmasi...'**
  String get searchAffirmation;

  /// No description provided for @error.
  ///
  /// In id, this message translates to:
  /// **'Kesalahan'**
  String get error;

  /// No description provided for @loading.
  ///
  /// In id, this message translates to:
  /// **'Memuat...'**
  String get loading;

  /// No description provided for @appLocked.
  ///
  /// In id, this message translates to:
  /// **'AkenPro Cards Terkunci'**
  String get appLocked;

  /// No description provided for @unlock.
  ///
  /// In id, this message translates to:
  /// **'Buka Kunci'**
  String get unlock;

  /// No description provided for @unlockApp.
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get unlockApp;

  /// No description provided for @useBiometric.
  ///
  /// In id, this message translates to:
  /// **'Gunakan Biometrik'**
  String get useBiometric;

  /// No description provided for @useDeviceCredential.
  ///
  /// In id, this message translates to:
  /// **'Gunakan PIN/Password Perangkat'**
  String get useDeviceCredential;

  /// No description provided for @appLock.
  ///
  /// In id, this message translates to:
  /// **'Kunci Aplikasi'**
  String get appLock;

  /// No description provided for @appLockActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get appLockActive;

  /// No description provided for @appLockInactive.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get appLockInactive;

  /// No description provided for @disableAppLock.
  ///
  /// In id, this message translates to:
  /// **'Nonaktifkan Kunci Aplikasi'**
  String get disableAppLock;

  /// No description provided for @lockMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Kunci'**
  String get lockMode;

  /// No description provided for @lockModeNone.
  ///
  /// In id, this message translates to:
  /// **'Tidak Dikunci'**
  String get lockModeNone;

  /// No description provided for @lockModeStartup.
  ///
  /// In id, this message translates to:
  /// **'Kunci Saat Startup'**
  String get lockModeStartup;

  /// No description provided for @lockModeIdle1.
  ///
  /// In id, this message translates to:
  /// **'Kunci Setelah 1 Menit Idle'**
  String get lockModeIdle1;

  /// No description provided for @lockModeIdle5.
  ///
  /// In id, this message translates to:
  /// **'Kunci Setelah 5 Menit Idle'**
  String get lockModeIdle5;

  /// No description provided for @lockModeResume.
  ///
  /// In id, this message translates to:
  /// **'Selalu Kunci Saat Resume'**
  String get lockModeResume;

  /// No description provided for @privacyMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Privasi'**
  String get privacyMode;

  /// No description provided for @privacyModeDesc.
  ///
  /// In id, this message translates to:
  /// **'Blokir screenshot, rekaman layar, dan pratinjau recent apps'**
  String get privacyModeDesc;

  /// No description provided for @language.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get language;

  /// No description provided for @languageIndonesian.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @languageEnglish.
  ///
  /// In id, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @reminderCenter.
  ///
  /// In id, this message translates to:
  /// **'Pusat Pengingat'**
  String get reminderCenter;

  /// No description provided for @reminderDefaultTimes.
  ///
  /// In id, this message translates to:
  /// **'Default: 06:00, 12:00, 18:00, 22:00'**
  String get reminderDefaultTimes;

  /// No description provided for @reminderGoalCard.
  ///
  /// In id, this message translates to:
  /// **'Waktunya membaca Goal Card Anda.'**
  String get reminderGoalCard;

  /// No description provided for @prosperityMode.
  ///
  /// In id, this message translates to:
  /// **'Prosperity Mode'**
  String get prosperityMode;

  /// No description provided for @prosperityModeDesc.
  ///
  /// In id, this message translates to:
  /// **'Afirmasi otomatis berkala'**
  String get prosperityModeDesc;

  /// No description provided for @miracleMode.
  ///
  /// In id, this message translates to:
  /// **'Miracle Mode'**
  String get miracleMode;

  /// No description provided for @miracleModeDesc.
  ///
  /// In id, this message translates to:
  /// **'Afirmasi harapan & mujizat sepanjang hari'**
  String get miracleModeDesc;

  /// No description provided for @miracleFrequency.
  ///
  /// In id, this message translates to:
  /// **'Frekuensi Miracle Mode'**
  String get miracleFrequency;

  /// No description provided for @focusMode.
  ///
  /// In id, this message translates to:
  /// **'Focus Mode'**
  String get focusMode;

  /// No description provided for @focusModeDesc.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan pengingat layar penuh'**
  String get focusModeDesc;

  /// No description provided for @smartReminder.
  ///
  /// In id, this message translates to:
  /// **'Smart Reminder'**
  String get smartReminder;

  /// No description provided for @smartReminderDesc.
  ///
  /// In id, this message translates to:
  /// **'AI memilih waktu terbaik berdasarkan kebiasaan Anda'**
  String get smartReminderDesc;

  /// No description provided for @vibrationPattern.
  ///
  /// In id, this message translates to:
  /// **'Pola Getaran'**
  String get vibrationPattern;

  /// No description provided for @vibrationShort.
  ///
  /// In id, this message translates to:
  /// **'Pendek'**
  String get vibrationShort;

  /// No description provided for @vibrationMedium.
  ///
  /// In id, this message translates to:
  /// **'Sedang'**
  String get vibrationMedium;

  /// No description provided for @vibrationStrong.
  ///
  /// In id, this message translates to:
  /// **'Kuat'**
  String get vibrationStrong;

  /// No description provided for @vibrationCustom.
  ///
  /// In id, this message translates to:
  /// **'Kustom'**
  String get vibrationCustom;

  /// No description provided for @soundPreview.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau Suara Notifikasi'**
  String get soundPreview;

  /// No description provided for @intervalMinutes.
  ///
  /// In id, this message translates to:
  /// **'{minutes} menit'**
  String intervalMinutes(int minutes);

  /// No description provided for @affirmationVoice.
  ///
  /// In id, this message translates to:
  /// **'Suara Afirmasi'**
  String get affirmationVoice;

  /// No description provided for @masterVoice.
  ///
  /// In id, this message translates to:
  /// **'Suara Master'**
  String get masterVoice;

  /// No description provided for @masterVoiceDesc.
  ///
  /// In id, this message translates to:
  /// **'Suara Master — pria berumur, intonasi berat'**
  String get masterVoiceDesc;

  /// No description provided for @voiceLanguage.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Suara'**
  String get voiceLanguage;

  /// No description provided for @previewMasterVoice.
  ///
  /// In id, this message translates to:
  /// **'Dengarkan Contoh Suara Master'**
  String get previewMasterVoice;

  /// No description provided for @previewMasterVoiceDesc.
  ///
  /// In id, this message translates to:
  /// **'Preview intonasi afirmasi'**
  String get previewMasterVoiceDesc;

  /// No description provided for @affirmationVoicePage.
  ///
  /// In id, this message translates to:
  /// **'Halaman Suara Afirmasi'**
  String get affirmationVoicePage;

  /// No description provided for @audioAffirmation.
  ///
  /// In id, this message translates to:
  /// **'Audio Afirmation'**
  String get audioAffirmation;

  /// No description provided for @premiumFeatures.
  ///
  /// In id, this message translates to:
  /// **'Fitur Premium'**
  String get premiumFeatures;

  /// No description provided for @premiumFeaturesV3.
  ///
  /// In id, this message translates to:
  /// **'Fitur Premium V3'**
  String get premiumFeaturesV3;

  /// No description provided for @comingSoon.
  ///
  /// In id, this message translates to:
  /// **'Segera Hadir'**
  String get comingSoon;

  /// No description provided for @about.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get about;

  /// No description provided for @addAffirmation.
  ///
  /// In id, this message translates to:
  /// **'Tambah Afirmasi'**
  String get addAffirmation;

  /// No description provided for @editAffirmation.
  ///
  /// In id, this message translates to:
  /// **'Edit Afirmasi'**
  String get editAffirmation;

  /// No description provided for @title.
  ///
  /// In id, this message translates to:
  /// **'Judul'**
  String get title;

  /// No description provided for @content.
  ///
  /// In id, this message translates to:
  /// **'Konten'**
  String get content;

  /// No description provided for @category.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get category;

  /// No description provided for @playMasterVoice.
  ///
  /// In id, this message translates to:
  /// **'Putar Suara Master'**
  String get playMasterVoice;

  /// No description provided for @readGoalCard.
  ///
  /// In id, this message translates to:
  /// **'Baca Goal Card'**
  String get readGoalCard;

  /// No description provided for @createGoal.
  ///
  /// In id, this message translates to:
  /// **'Buat Goal Card'**
  String get createGoal;

  /// No description provided for @editGoal.
  ///
  /// In id, this message translates to:
  /// **'Edit Goal Card'**
  String get editGoal;

  /// No description provided for @noGoals.
  ///
  /// In id, this message translates to:
  /// **'Belum ada Goal Card'**
  String get noGoals;

  /// No description provided for @createFirstGoal.
  ///
  /// In id, this message translates to:
  /// **'Buat Goal Card pertama Anda'**
  String get createFirstGoal;

  /// No description provided for @targetAmount.
  ///
  /// In id, this message translates to:
  /// **'Target Finansial'**
  String get targetAmount;

  /// No description provided for @targetDate.
  ///
  /// In id, this message translates to:
  /// **'Target Tanggal'**
  String get targetDate;

  /// No description provided for @alreadyRead.
  ///
  /// In id, this message translates to:
  /// **'Saya Sudah Membaca'**
  String get alreadyRead;

  /// No description provided for @remindAgain10Min.
  ///
  /// In id, this message translates to:
  /// **'Ingatkan Lagi 10 Menit'**
  String get remindAgain10Min;

  /// No description provided for @fullscreenReminder.
  ///
  /// In id, this message translates to:
  /// **'Pengingat Fokus'**
  String get fullscreenReminder;

  /// No description provided for @disclaimerTitle.
  ///
  /// In id, this message translates to:
  /// **'Pernyataan Penting'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerText.
  ///
  /// In id, this message translates to:
  /// **'AkenPro Cards adalah alat pengembangan diri yang membantu pengguna membangun kebiasaan positif, fokus terhadap tujuan, dan refleksi pribadi. Hasil yang diperoleh setiap pengguna dapat berbeda-beda tergantung tindakan, keputusan, dan keadaan masing-masing.'**
  String get disclaimerText;

  /// No description provided for @disclaimerAgree.
  ///
  /// In id, this message translates to:
  /// **'Saya memahami dan menyetujui'**
  String get disclaimerAgree;

  /// No description provided for @onboardingWelcome.
  ///
  /// In id, this message translates to:
  /// **'Selamat Datang'**
  String get onboardingWelcome;

  /// No description provided for @onboardingWelcomeDesc.
  ///
  /// In id, this message translates to:
  /// **'Bangun fokus, disiplin, dan kebiasaan positif melalui Goal Card dan afirmasi harian.'**
  String get onboardingWelcomeDesc;

  /// No description provided for @onboardingGoal.
  ///
  /// In id, this message translates to:
  /// **'Apa tujuan utama Anda?'**
  String get onboardingGoal;

  /// No description provided for @onboardingGoalFinancial.
  ///
  /// In id, this message translates to:
  /// **'Finansial'**
  String get onboardingGoalFinancial;

  /// No description provided for @onboardingGoalBusiness.
  ///
  /// In id, this message translates to:
  /// **'Bisnis'**
  String get onboardingGoalBusiness;

  /// No description provided for @onboardingGoalCareer.
  ///
  /// In id, this message translates to:
  /// **'Karier'**
  String get onboardingGoalCareer;

  /// No description provided for @onboardingGoalHealth.
  ///
  /// In id, this message translates to:
  /// **'Kesehatan'**
  String get onboardingGoalHealth;

  /// No description provided for @onboardingGoalFamily.
  ///
  /// In id, this message translates to:
  /// **'Keluarga'**
  String get onboardingGoalFamily;

  /// No description provided for @onboardingGoalSpiritual.
  ///
  /// In id, this message translates to:
  /// **'Spiritual'**
  String get onboardingGoalSpiritual;

  /// No description provided for @onboardingCreateGoal.
  ///
  /// In id, this message translates to:
  /// **'Buat Goal Card Pertama'**
  String get onboardingCreateGoal;

  /// No description provided for @onboardingSchedule.
  ///
  /// In id, this message translates to:
  /// **'Pilih Jadwal Reminder'**
  String get onboardingSchedule;

  /// No description provided for @onboardingNotifications.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan Notifikasi'**
  String get onboardingNotifications;

  /// No description provided for @onboardingNotificationsDesc.
  ///
  /// In id, this message translates to:
  /// **'Izinkan notifikasi agar kami dapat mengingatkan Anda membaca Goal Card.'**
  String get onboardingNotificationsDesc;

  /// No description provided for @onboardingDone.
  ///
  /// In id, this message translates to:
  /// **'Semua Siap!'**
  String get onboardingDone;

  /// No description provided for @onboardingDoneDesc.
  ///
  /// In id, this message translates to:
  /// **'Mulai perjalanan pengembangan diri Anda hari ini.'**
  String get onboardingDoneDesc;

  /// No description provided for @paywallTitle.
  ///
  /// In id, this message translates to:
  /// **'Upgrade ke Premium'**
  String get paywallTitle;

  /// No description provided for @paywallSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Buka semua fitur tanpa batas'**
  String get paywallSubtitle;

  /// No description provided for @planMonthly.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get planMonthly;

  /// No description provided for @planYearly.
  ///
  /// In id, this message translates to:
  /// **'Tahunan'**
  String get planYearly;

  /// No description provided for @planLifetime.
  ///
  /// In id, this message translates to:
  /// **'Seumur Hidup'**
  String get planLifetime;

  /// No description provided for @subscribe.
  ///
  /// In id, this message translates to:
  /// **'Berlangganan'**
  String get subscribe;

  /// No description provided for @premiumRequired.
  ///
  /// In id, this message translates to:
  /// **'Fitur Premium'**
  String get premiumRequired;

  /// No description provided for @premiumRequiredDesc.
  ///
  /// In id, this message translates to:
  /// **'Upgrade ke Premium untuk mengakses fitur ini.'**
  String get premiumRequiredDesc;

  /// No description provided for @upgradeNow.
  ///
  /// In id, this message translates to:
  /// **'Upgrade Sekarang'**
  String get upgradeNow;

  /// No description provided for @freeLimitGoals.
  ///
  /// In id, this message translates to:
  /// **'Batas gratis: {count} Goal Card'**
  String freeLimitGoals(int count);

  /// No description provided for @freeLimitVision.
  ///
  /// In id, this message translates to:
  /// **'Batas gratis: {count} Vision Board'**
  String freeLimitVision(int count);

  /// No description provided for @categoryProsperity.
  ///
  /// In id, this message translates to:
  /// **'Kemakmuran'**
  String get categoryProsperity;

  /// No description provided for @categoryBusiness.
  ///
  /// In id, this message translates to:
  /// **'Tujuan Bisnis'**
  String get categoryBusiness;

  /// No description provided for @categoryIdentity.
  ///
  /// In id, this message translates to:
  /// **'Identitas Diri'**
  String get categoryIdentity;

  /// No description provided for @categoryLeadership.
  ///
  /// In id, this message translates to:
  /// **'Leadership'**
  String get categoryLeadership;

  /// No description provided for @categorySpiritual.
  ///
  /// In id, this message translates to:
  /// **'Spiritual'**
  String get categorySpiritual;

  /// No description provided for @categoryHealth.
  ///
  /// In id, this message translates to:
  /// **'Kesehatan'**
  String get categoryHealth;

  /// No description provided for @categoryMiracle.
  ///
  /// In id, this message translates to:
  /// **'Harapan & Mujizat'**
  String get categoryMiracle;

  /// No description provided for @notifTitle.
  ///
  /// In id, this message translates to:
  /// **'AkenPro Cards'**
  String get notifTitle;

  /// No description provided for @notifGoalCard.
  ///
  /// In id, this message translates to:
  /// **'Waktunya membaca Goal Card Anda.'**
  String get notifGoalCard;

  /// No description provided for @notifGoalCardPersonal.
  ///
  /// In id, this message translates to:
  /// **'{name}, sudahkah Anda membaca Goal Card hari ini?'**
  String notifGoalCardPersonal(String name);

  /// No description provided for @notifGoalCardTarget.
  ///
  /// In id, this message translates to:
  /// **'Target Anda sedang menunggu tindakan Anda.'**
  String get notifGoalCardTarget;

  /// No description provided for @notifBuildFuture.
  ///
  /// In id, this message translates to:
  /// **'Waktunya membangun masa depan yang Anda inginkan. Baca Goal Card sekarang.'**
  String get notifBuildFuture;

  /// No description provided for @notifAffirmationSession.
  ///
  /// In id, this message translates to:
  /// **'Jangan lewatkan sesi afirmasi hari ini. Buka sekarang.'**
  String get notifAffirmationSession;

  /// No description provided for @notifMiracleHope.
  ///
  /// In id, this message translates to:
  /// **'Selalu ada harapan baru bahkan ketika keadaan tampak tidak memungkinkan.'**
  String get notifMiracleHope;

  /// No description provided for @gratitude.
  ///
  /// In id, this message translates to:
  /// **'Syukur'**
  String get gratitude;

  /// No description provided for @opportunity.
  ///
  /// In id, this message translates to:
  /// **'Peluang'**
  String get opportunity;

  /// No description provided for @lesson.
  ///
  /// In id, this message translates to:
  /// **'Pelajaran'**
  String get lesson;

  /// No description provided for @tomorrowFocus.
  ///
  /// In id, this message translates to:
  /// **'Fokus Besok'**
  String get tomorrowFocus;

  /// No description provided for @newJournalEntry.
  ///
  /// In id, this message translates to:
  /// **'Entri Jurnal Baru'**
  String get newJournalEntry;

  /// No description provided for @noJournalEntries.
  ///
  /// In id, this message translates to:
  /// **'Belum ada entri jurnal'**
  String get noJournalEntries;

  /// No description provided for @addVisionImage.
  ///
  /// In id, this message translates to:
  /// **'Tambah Gambar'**
  String get addVisionImage;

  /// No description provided for @noVisionImages.
  ///
  /// In id, this message translates to:
  /// **'Belum ada gambar vision board'**
  String get noVisionImages;

  /// No description provided for @totalReads.
  ///
  /// In id, this message translates to:
  /// **'Total Bacaan'**
  String get totalReads;

  /// No description provided for @currentStreak.
  ///
  /// In id, this message translates to:
  /// **'Streak Saat Ini'**
  String get currentStreak;

  /// No description provided for @bestStreak.
  ///
  /// In id, this message translates to:
  /// **'Streak Terbaik'**
  String get bestStreak;

  /// No description provided for @prosperityScore.
  ///
  /// In id, this message translates to:
  /// **'Skor Kemakmuran'**
  String get prosperityScore;

  /// No description provided for @daily.
  ///
  /// In id, this message translates to:
  /// **'Harian'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In id, this message translates to:
  /// **'Mingguan'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get monthly;

  /// No description provided for @developerMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Developer'**
  String get developerMode;

  /// No description provided for @version.
  ///
  /// In id, this message translates to:
  /// **'Versi {version}'**
  String version(String version);

  /// No description provided for @cloudSync.
  ///
  /// In id, this message translates to:
  /// **'Cloud Sync'**
  String get cloudSync;

  /// No description provided for @aiCoach.
  ///
  /// In id, this message translates to:
  /// **'AI Coach'**
  String get aiCoach;

  /// No description provided for @exportPdf.
  ///
  /// In id, this message translates to:
  /// **'Export PDF'**
  String get exportPdf;

  /// No description provided for @customThemes.
  ///
  /// In id, this message translates to:
  /// **'Tema Kustom'**
  String get customThemes;

  /// No description provided for @startupPreparing.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan aplikasi'**
  String get startupPreparing;

  /// No description provided for @startupDatabase.
  ///
  /// In id, this message translates to:
  /// **'Memuat database'**
  String get startupDatabase;

  /// No description provided for @startupMigration.
  ///
  /// In id, this message translates to:
  /// **'Mengamankan data'**
  String get startupMigration;

  /// No description provided for @startupPreferences.
  ///
  /// In id, this message translates to:
  /// **'Memuat pengaturan'**
  String get startupPreferences;

  /// No description provided for @startupSecurity.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa keamanan'**
  String get startupSecurity;

  /// No description provided for @startupNotifications.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan pengingat'**
  String get startupNotifications;

  /// No description provided for @startupReady.
  ///
  /// In id, this message translates to:
  /// **'Siap'**
  String get startupReady;

  /// No description provided for @startupFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat aplikasi'**
  String get startupFailed;

  /// No description provided for @startupRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba Lagi'**
  String get startupRetry;

  /// No description provided for @mediaLibrary.
  ///
  /// In id, this message translates to:
  /// **'Multimedia Library'**
  String get mediaLibrary;

  /// No description provided for @goalWizard.
  ///
  /// In id, this message translates to:
  /// **'Goal Wizard'**
  String get goalWizard;

  /// No description provided for @dailyGoalReview.
  ///
  /// In id, this message translates to:
  /// **'Daily Goal Review'**
  String get dailyGoalReview;

  /// No description provided for @nightReprogramming.
  ///
  /// In id, this message translates to:
  /// **'Night Reprogramming'**
  String get nightReprogramming;

  /// No description provided for @smartScore.
  ///
  /// In id, this message translates to:
  /// **'SMART Score'**
  String get smartScore;

  /// No description provided for @addMedia.
  ///
  /// In id, this message translates to:
  /// **'Tambah Media'**
  String get addMedia;

  /// No description provided for @dailyMediaReminder.
  ///
  /// In id, this message translates to:
  /// **'Luangkan 10 menit untuk mengembangkan diri hari ini.'**
  String get dailyMediaReminder;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
