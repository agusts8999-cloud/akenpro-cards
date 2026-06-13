import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

class NotificationMessages {
  static String randomGoalMessage(AppLocalizations l10n, String userName) {
    final messages = [
      l10n.notifGoalCardPersonal(userName),
      l10n.notifGoalCardTarget,
      l10n.notifBuildFuture,
      l10n.notifAffirmationSession,
      l10n.notifGoalCard,
    ];
    messages.shuffle();
    return messages.first;
  }

  static List<int> vibrationPatternFor(String pattern) {
    switch (pattern) {
      case 'short':
        return [0, 200, 100, 200];
      case 'medium':
        return [0, 300, 150, 300, 150, 300];
      case 'strong':
        return [0, 500, 200, 500, 200, 500, 200, 500];
      case 'custom':
        return [0, 100, 50, 100, 50, 200, 50, 300];
      default:
        return [0, 300, 150, 300];
    }
  }
}
