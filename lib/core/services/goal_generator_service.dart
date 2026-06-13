import 'package:intl/intl.dart';

import 'package:akenpro_cards/core/models/goal_wizard_data.dart';

class GoalGeneratorService {
  String generateBasic(GoalWizardData data) {
    final targetDate = DateFormat('dd MMMM yyyy', 'id_ID').format(data.resolveTargetDate());
    return '''
Saya bersyukur karena pada $targetDate, saya telah mencapai ${data.desiredOutcome.trim()}.

Saya mencapainya melalui tindakan yang konsisten, disiplin, dan penuh semangat.

Keberhasilan ini memberikan manfaat bagi saya dan orang-orang di sekitar saya.

Saya bersyukur karena tujuan ini telah terwujud.''';
  }

  String generateAdvanced(GoalWizardData data) {
    final targetDate = DateFormat('dd MMMM yyyy', 'id_ID').format(data.resolveTargetDate());
    final actionLine = data.firstAction.trim().isNotEmpty
        ? data.firstAction.trim()
        : 'tindakan yang konsisten setiap hari';
    final benefitLine = data.benefits.trim().isNotEmpty
        ? data.benefits.trim()
        : 'kehidupan yang lebih baik';
    final beneficiaryLine = data.beneficiaries.trim().isNotEmpty
        ? data.beneficiaries.trim()
        : 'saya dan orang-orang di sekitar saya';

    return '''
Saya bersyukur karena pada tanggal $targetDate saya telah ${data.desiredOutcome.trim()}.

Saya mencapainya melalui $actionLine, disiplin, dan komitmen level ${data.commitment}/10.

Keberhasilan ini memberikan manfaat: $benefitLine, terutama bagi $beneficiaryLine.

Saya bersyukur karena semua ini telah terwujud.''';
  }

  String generate(GoalWizardData data) {
    return data.advancedMode ? generateAdvanced(data) : generateBasic(data);
  }
}

class SmartGoalAnalyzer {
  SmartGoalAnalysis analyze(GoalWizardData data, String generatedContent) {
    final feedback = <String>[];
    var score = 0;

    final isClear = data.desiredOutcome.trim().length >= 10;
    if (isClear) {
      score += 20;
    } else {
      feedback.add('Buat tujuan lebih spesifik dan jelas.');
    }

    final hasNumbers = RegExp(r'\d').hasMatch(data.desiredOutcome);
    final isMeasurable = hasNumbers || data.desiredOutcome.length >= 20;
    if (isMeasurable) {
      score += 20;
    } else {
      feedback.add('Tambahkan angka atau indikator yang terukur.');
    }

    final hasDeadline = data.timeframe.isNotEmpty;
    if (hasDeadline) {
      score += 20;
    } else {
      feedback.add('Tetapkan target waktu yang jelas.');
    }

    final isRealistic = data.obstacles.trim().length >= 5 && data.firstAction.trim().length >= 5;
    if (isRealistic) {
      score += 20;
    } else {
      feedback.add('Identifikasi hambatan dan tindakan pertama yang konkret.');
    }

    final isInspiring = data.whyImportant.trim().length >= 10 && data.benefits.trim().length >= 10;
    if (isInspiring) {
      score += 20;
    } else {
      feedback.add('Perkuat alasan pribadi dan manfaat yang dirasakan.');
    }

    if (data.commitment >= 8) score = (score + 5).clamp(0, 100);
    if (generatedContent.length > 120) score = (score + 5).clamp(0, 100);

    return SmartGoalAnalysis(
      score: score.clamp(0, 100),
      isClear: isClear,
      isMeasurable: isMeasurable,
      hasDeadline: hasDeadline,
      isRealistic: isRealistic,
      isInspiring: isInspiring,
      feedback: feedback,
    );
  }
}
