import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/app_state_providers.dart';
import '../widgets/glass_card.dart';
import '../utils/theme.dart';

class StressHistoryScreen extends ConsumerWidget {
  const StressHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyRecordsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Physiological History', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.5)),
        centerTitle: true,
      ),
      body: Container(
        decoration: MirrorTheme.calmGradient(context),
        child: SafeArea(
          child: historyAsync.when(
            data: (records) {
              if (records.isEmpty) {
                return const Center(
                  child: Text(
                    'No analytical tracking structures verified yet.',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                );
              }

              final chartRecords = records.length > 7 
                  ? records.sublist(records.length - 7) 
                  : records;

              return ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                children: [
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          '7-Period Dynamic Stress Trend', 
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: -0.2)
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 160,
                          child: LineChart(
                            LineChartData(
                              gridData: const FlGridData(show: false),
                              titlesData: const FlTitlesData(show: false),
                              borderData: FlBorderData(show: false),
                              minY: 0.5,
                              maxY: 3.5,
                              lineBarsData: [
                                LineChartBarData(
                                  spots: chartRecords.asMap().entries.map((entry) {
                                    double val = 1.0;
                                    if (entry.value.level == 'Moderate') val = 2.0;
                                    if (entry.value.level == 'High') val = 3.0;
                                    return FlSpot(entry.key.toDouble(), val);
                                  }).toList(),
                                  isCurved: true,
                                  curveSmoothness: 0.2, // ✅ FIXED: Replaced invalid curveRadius
                                  color: MirrorTheme.calmTeal,
                                  barWidth: 4,
                                  isStrokeCapRound: true,
                                  dotData: const FlDotData(show: true), // ✅ FIXED: Removed getDotNavigator
                                  belowBarData: BarAreaData(
                                    show: true, 
                                    color: MirrorTheme.calmTeal.withOpacity(0.12)
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 28),
                  
                  const Text(
                    'Chronological History Architecture', 
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3)
                  ),
                  const SizedBox(height: 12),
                  
                  ...records.reversed.map((rec) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text(
                              '${rec.mood} • ${rec.level} Baseline', 
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: -0.1)
                            ),
                            subtitle: rec.note.isNotEmpty 
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 6.0),
                                    child: Text(
                                      rec.note, 
                                      style: TextStyle(
                                        fontSize: 13, 
                                        height: 1.3, 
                                        color: isDark ? Colors.white60 : Colors.black87.withOpacity(0.6), // ✅ FIXED: Removed black60
                                      )
                                    ),
                                  )
                                : null,
                            trailing: Text(
                              '${rec.timestamp.day}/${rec.timestamp.month}',
                              style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      )),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator.adaptive()),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text('Error validating profiles: $err', textAlign: TextAlign.center),
              ),
            ),
          ),
        ),
      ),
    );
  }
}