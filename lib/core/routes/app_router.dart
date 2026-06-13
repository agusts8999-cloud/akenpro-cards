import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/providers/startup_provider.dart';
import 'package:akenpro_cards/features/affirmation/presentation/affirmation_screen.dart';
import 'package:akenpro_cards/features/affirmation/presentation/affirmation_fullscreen_screen.dart';
import 'package:akenpro_cards/features/affirmation/presentation/affirmation_voice_screen.dart';
import 'package:akenpro_cards/features/audio/presentation/audio_screen.dart';
import 'package:akenpro_cards/features/dashboard/presentation/dashboard_screen.dart';
import 'package:akenpro_cards/features/goal_card/presentation/goal_form_screen.dart';
import 'package:akenpro_cards/features/goal_wizard/presentation/goal_review_screen.dart';
import 'package:akenpro_cards/features/goal_wizard/presentation/goal_wizard_screen.dart';
import 'package:akenpro_cards/features/media_library/presentation/media_add_screen.dart';
import 'package:akenpro_cards/features/media_library/presentation/media_detail_screen.dart';
import 'package:akenpro_cards/features/media_library/presentation/media_library_screen.dart';
import 'package:akenpro_cards/features/media_library/presentation/media_player_screens.dart';
import 'package:akenpro_cards/features/media_library/presentation/media_video_pdf_screens.dart';
import 'package:akenpro_cards/features/media_library/presentation/playlist_screens.dart';
import 'package:akenpro_cards/features/goal_card/presentation/goal_card_screen.dart';
import 'package:akenpro_cards/features/goal_card/presentation/goal_read_screen.dart';
import 'package:akenpro_cards/features/journal/presentation/journal_screen.dart';
import 'package:akenpro_cards/features/onboarding/presentation/onboarding_screen.dart';
import 'package:akenpro_cards/features/premium/presentation/paywall_screen.dart';
import 'package:akenpro_cards/features/reminder/presentation/fullscreen_reminder_screen.dart';
import 'package:akenpro_cards/features/settings/presentation/app_lock_screen.dart';
import 'package:akenpro_cards/features/settings/presentation/settings_screen.dart';
import 'package:akenpro_cards/features/splash/presentation/splash_screen.dart';
import 'package:akenpro_cards/features/statistics/presentation/statistics_screen.dart';
import 'package:akenpro_cards/features/vision_board/presentation/vision_board_screen.dart';
import 'package:akenpro_cards/presentation/shell/main_shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final startup = ref.watch(startupProvider);
  final refresh = ref.watch(startupRefreshListenableProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final loc = state.matchedLocation;

      if (!startup.isReady) {
        return loc == '/splash' ? null : '/splash';
      }

      if (loc == '/splash') {
        return startup.onboardingDone ? '/' : '/onboarding';
      }

      if (!startup.onboardingDone && loc != '/onboarding') {
        return '/onboarding';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: '/goals',
            pageBuilder: (context, state) => const NoTransitionPage(child: GoalCardScreen()),
          ),
          GoRoute(
            path: '/affirmations',
            pageBuilder: (context, state) => const NoTransitionPage(child: AffirmationScreen()),
          ),
          GoRoute(
            path: '/vision',
            pageBuilder: (context, state) => const NoTransitionPage(child: VisionBoardScreen()),
          ),
          GoRoute(
            path: '/journal',
            pageBuilder: (context, state) => const NoTransitionPage(child: JournalScreen()),
          ),
        ],
      ),
      GoRoute(
        path: '/goals/read/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => GoalReadScreen(
          goalId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/goals/form',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => GoalFormScreen(
          goalId: state.extra as int?,
        ),
      ),
      GoRoute(
        path: '/goals/wizard',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GoalWizardScreen(),
      ),
      GoRoute(
        path: '/goals/review',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GoalReviewScreen(),
      ),
      GoRoute(
        path: '/media',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const MediaLibraryScreen(),
      ),
      GoRoute(
        path: '/media/add',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const MediaAddScreen(),
      ),
      GoRoute(
        path: '/media/detail/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MediaDetailScreen(
          mediaId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/media/youtube/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MediaYoutubePlayerScreen(
          mediaId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/media/audio/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MediaAudioPlayerScreen(
          mediaId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/media/video/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MediaVideoPlayerScreen(
          mediaId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/media/pdf/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MediaPdfViewerScreen(
          mediaId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/media/playlists',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PlaylistListScreen(),
      ),
      GoRoute(
        path: '/media/playlists/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => PlaylistDetailScreen(
          playlistId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/affirmations/fullscreen',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AffirmationFullscreenScreen(
          startIndex: state.extra as int? ?? 0,
        ),
      ),
      GoRoute(
        path: '/affirmations/voice',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AffirmationVoiceScreen(),
      ),
      GoRoute(
        path: '/audio',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AudioScreen(),
      ),
      GoRoute(
        path: '/statistics',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const StatisticsScreen(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/lock',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AppLockScreen(),
      ),
      GoRoute(
        path: '/reminder/fullscreen',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const FullscreenReminderScreen(),
      ),
      GoRoute(
        path: '/paywall',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PaywallScreen(),
      ),
    ],
  );
});
