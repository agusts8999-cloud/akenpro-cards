import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/features/affirmation/presentation/affirmation_screen.dart';
import 'package:akenpro_cards/features/affirmation/presentation/affirmation_fullscreen_screen.dart';
import 'package:akenpro_cards/features/affirmation/presentation/affirmation_voice_screen.dart';
import 'package:akenpro_cards/features/audio/presentation/audio_screen.dart';
import 'package:akenpro_cards/features/dashboard/presentation/dashboard_screen.dart';
import 'package:akenpro_cards/features/goal_card/presentation/goal_form_screen.dart';
import 'package:akenpro_cards/features/goal_card/presentation/goal_card_screen.dart';
import 'package:akenpro_cards/features/goal_card/presentation/goal_read_screen.dart';
import 'package:akenpro_cards/features/journal/presentation/journal_screen.dart';
import 'package:akenpro_cards/features/settings/presentation/app_lock_screen.dart';
import 'package:akenpro_cards/features/settings/presentation/settings_screen.dart';
import 'package:akenpro_cards/features/statistics/presentation/statistics_screen.dart';
import 'package:akenpro_cards/features/vision_board/presentation/vision_board_screen.dart';
import 'package:akenpro_cards/presentation/shell/main_shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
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
    ],
  );
});
