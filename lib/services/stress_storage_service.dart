import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/stress_record.dart';

class StressStorageService {
  static const String _historyKey = 'stress_history_records';
  static const String _achievementKey = 'unlocked_achievements';

  static Future<void> saveRecord(StressRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final records = await getRecords();
    records.add(record);
    
    final encoded = records.map((r) => jsonEncode(r.toMap())).toList();
    await prefs.setStringList(_historyKey, encoded);
  }

  static Future<List<StressRecord>> getRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final strings = prefs.getStringList(_historyKey);
    if (strings == null) return _getMockHistoricalData();
    return strings.map((s) => StressRecord.fromMap(jsonDecode(s))).toList();
  }

  /// ✅ ADDED: Clears the logged records from SharedPreferences
  static Future<void> clearAllRecords() async {
    final prefs = await SharedPreferences.getInstance();
    // This selectively removes ONLY your history records, leaving your 
    // unlocked achievements and user settings completely intact.
    await prefs.remove(_historyKey);
  }

  static Future<List<String>> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_achievementKey) ?? [];
  }

  static Future<void> unlockAchievement(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_achievementKey) ?? [];
    if (!current.contains(id)) {
      current.add(id);
      await prefs.setStringList(_achievementKey, current);
    }
  }

  static List<StressRecord> _getMockHistoricalData() {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final daysAgo = 6 - index;
      final date = now.subtract(Duration(days: daysAgo));
      final levels = ['Low', 'Moderate', 'High'];
      final moods = ['😌 Calm', '🙂 Good', '😐 Neutral', '😰 Anxious', '😡 Stressed'];
      return StressRecord(
        timestamp: date,
        level: levels[index % 3],
        note: "End of day reflection day -$daysAgo",
        mood: moods[index % 5],
      );
    });
  }
}