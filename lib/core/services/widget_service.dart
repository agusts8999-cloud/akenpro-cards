import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'package:akenpro_cards/core/database/database_helper.dart';
import 'package:akenpro_cards/core/models/goal_model.dart';

class WidgetService {
  WidgetService(this._db);

  final DatabaseHelper _db;

  static const androidWidgetName = 'AkenProWidgetProvider';

  Future<void> initialize() async {
    try {
      await updateWidget();
    } catch (e, st) {
      debugPrint('Widget init failed: $e\n$st');
    }
  }

  Future<GoalModel?> _getFavoriteGoal() async {
    final db = await _db.database;
    final rows = await db.query(
      'goals',
      where: 'is_favorite = ?',
      whereArgs: [1],
      orderBy: 'updated_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return GoalModel.fromMap(rows.first);
  }

  Future<void> updateWidget() async {
    try {
      final goal = await _getFavoriteGoal();
      if (goal == null) {
        await HomeWidget.saveWidgetData<String>('goal_title', 'AkenPro Cards');
        await HomeWidget.saveWidgetData<String>('goal_progress', '0%');
        await HomeWidget.saveWidgetData<String>('goal_countdown', 'Set your goal');
      } else {
        await HomeWidget.saveWidgetData<String>('goal_title', goal.title);
        final progress = goal.targetAmount > 0
            ? '${(goal.readCount * 10).clamp(0, 100)}%'
            : '${goal.readCount} reads';
        await HomeWidget.saveWidgetData<String>('goal_progress', progress);

        if (goal.targetDate != null) {
          final days = goal.targetDate!.difference(DateTime.now()).inDays;
          await HomeWidget.saveWidgetData<String>(
            'goal_countdown',
            days >= 0 ? '$days hari lagi' : 'Target tercapai',
          );
        } else {
          await HomeWidget.saveWidgetData<String>('goal_countdown', 'No deadline');
        }
      }
      await HomeWidget.updateWidget(
        name: androidWidgetName,
        androidName: androidWidgetName,
      );
    } catch (e, st) {
      debugPrint('Widget update failed: $e\n$st');
    }
  }
}
