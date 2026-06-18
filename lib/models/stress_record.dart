class StressRecord {
  final DateTime timestamp;
  final String level;
  final String note;
  final String mood;

  StressRecord({
    required this.timestamp,
    required this.level,
    required this.note,
    required this.mood,
  });

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'level': level,
      'note': note,
      'mood': mood,
    };
  }

  factory StressRecord.fromMap(Map<String, dynamic> map) {
    return StressRecord(
      timestamp: DateTime.parse(map['timestamp']),
      level: map['level'],
      note: map['note'],
      mood: map['mood'],
    );
  }
}