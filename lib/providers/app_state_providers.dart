import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/mock_health_service.dart';
import '../services/stress_storage_service.dart';
import '../models/stress_data.dart';
import '../models/stress_record.dart';
import '../models/grounding_anchor.dart';

// --- HEALTH SERVICES & BIOMETRIC DATA STREAMS ---
final healthServiceProvider = Provider((ref) => MockHealthService());

final stressStreamProvider = StreamProvider<StressData>((ref) {
  final service = ref.watch(healthServiceProvider);
  return service.stressStream;
});

// --- LIGHT/DARK INTERFACE SYSTEM CONFIGURATION ---
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, bool>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<bool> {
  ThemeModeNotifier() : super(false) {
    _loadTheme();
  }
  
  void _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('darkMode') ?? false;
  }
  
  void toggleTheme() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', state);
  }
}

// --- PERSISTENT HISTORY DATA REGISTRY ---
final historyRecordsProvider = AsyncNotifierProvider<HistoryRecordsNotifier, List<StressRecord>>(() {
  return HistoryRecordsNotifier();
});

class HistoryRecordsNotifier extends AsyncNotifier<List<StressRecord>> {
  @override
  Future<List<StressRecord>> build() async {
    return StressStorageService.getRecords();
  }

  Future<void> addRecord(StressRecord record) async {
    state = const AsyncValue.loading();
    await StressStorageService.saveRecord(record);
    state = await AsyncValue.guard(() => StressStorageService.getRecords());
  }

  Future<void> clearHistory() async {
    state = const AsyncValue.loading();
    await StressStorageService.clearAllRecords(); 
    state = const AsyncValue.data([]); 
  }
}

// --- DYNAMIC SYSTEM ACHIEVEMENT MILESTONES ---
final achievementProvider = AsyncNotifierProvider<AchievementNotifier, List<String>>(() {
  return AchievementNotifier();
});

class AchievementNotifier extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() async {
    return StressStorageService.getAchievements();
  }

  Future<void> triggerUnlock(String id) async {
    // Avoid double processing network or storage loops if already saved
    final current = state.value ?? [];
    if (current.contains(id)) return;

    await StressStorageService.unlockAchievement(id);
    state = await AsyncValue.guard(() => StressStorageService.getAchievements());
  }

  Future<void> resetAchievements() async {
    // Optional helper invoked during global sweeps
    state = const AsyncValue.data([]);
  }
}

// --- ANTI-ANXIETY GROUNDING MATRICES ARCHITECTURE ---
final groundingAnchorsProvider = StateNotifierProvider<GroundingAnchorsNotifier, List<GroundingAnchor>>((ref) {
  return GroundingAnchorsNotifier();
});

class GroundingAnchorsNotifier extends StateNotifier<List<GroundingAnchor>> {
  static const String _storageKey = 'grounding_anchors_list';

  GroundingAnchorsNotifier() : super([]) {
    _loadAnchors();
  }

  Future<void> _loadAnchors() async {
    final prefs = await SharedPreferences.getInstance();
    final String? rawData = prefs.getString(_storageKey);
    if (rawData != null) {
      final List decoded = jsonDecode(rawData);
      state = decoded.map((item) => GroundingAnchor.fromJson(item)).toList();
    } else {
      // Establish pristine operational safety profile if store is empty
      state = [
        GroundingAnchor(
          id: 'default', 
          pet: 'Cat', 
          lovedOneName: 'Mom', 
          lovedOnePhone: '', 
          comfortFood: 'Chai'
        )
      ];
    }
  }

  Future<void> saveAnchor(GroundingAnchor anchor) async {
    final index = state.indexWhere((element) => element.id == anchor.id);
    if (index != -1) {
      state = [...state..[index] = anchor];
    } else {
      state = [...state, anchor];
    }
    await _syncToDisk();
  }

  Future<void> deleteAnchor(String id) async {
    if (state.length <= 1) return; // Retain safety index floor
    state = state.where((element) => element.id != id).toList();
    await _syncToDisk();
  }

  Future<void> resetToFactoryDefault() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    state = [
      GroundingAnchor(
        id: 'default', 
        pet: 'Cat', 
        lovedOneName: 'Mom', 
        lovedOnePhone: '', 
        comfortFood: 'Chai'
      )
    ];
  }

  Future<void> _syncToDisk() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(state.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}

// --- GLOBAL BACKEND SYSTEM RESET CONTROLLER ---
/// Trigger this method directly when the user confirms 'Clear Local Data' inside SettingsScreen
Future<void> clearAllLocalData(WidgetRef ref) async {
  // 1. Flush historical stress entries from the primary service layer
  await ref.read(historyRecordsProvider.notifier).clearHistory();
  
  // 2. Clear out local storage memory keys for achievements
  await ref.read(achievementProvider.notifier).resetAchievements();
  
  // 3. Purge custom anchor sets and fallback back to core parameters
  await ref.read(groundingAnchorsProvider.notifier).resetToFactoryDefault();
}