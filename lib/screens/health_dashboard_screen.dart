import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui' as ui;
import '../providers/health_provider.dart';
import '../models/health_data.dart';
import '../utils/theme.dart';

class HealthDashboardScreen extends ConsumerWidget {
  const HealthDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(healthDataProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Richer, depth-focused container background coloring
    final cardBgColor = isDark 
        ? Colors.white.withOpacity(0.06) 
        : Colors.black.withOpacity(0.03);
    final borderColor = isDark 
        ? Colors.white.withOpacity(0.12) 
        : Colors.black.withOpacity(0.08);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Biometric Center', 
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22, letterSpacing: -0.5)
        ),
        centerTitle: false,
        actions: [
          // Live connection status badge indicator pulsing with data streams
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Chip(
              avatar: const Icon(Icons.watch_rounded, size: 16, color: Colors.greenAccent),
              label: const Text('SYNCED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
              backgroundColor: Colors.greenAccent.withOpacity(0.1),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF0F1319), const Color(0xFF161C24), const Color(0xFF1B232E)]
                : [const Color(0xFFF4F7FA), const Color(0xFFE9EFF5), const Color(0xFFF4F7FA)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: healthAsync.when(
            data: (healthData) {
              // Calculate real progress percentages for data visuals
              final stepGoalProgress = (healthData.steps / 10000).clamp(0.0, 1.0);

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Hero Ring Component - Showcases critical user focus metric in high definition
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: _buildHeroProgressCard(context, healthData.steps, stepGoalProgress, isDark, cardBgColor, borderColor),
                    ),
                  ),

                  // Section Header Title
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      child: Text(
                        'Daily Dimensions',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white70 : Colors.black54,
                          letterSpacing: 0.5
                        ),
                      ),
                    ),
                  ),

                  // Grid / List Layout Matrix
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildMetricCard(
                          context,
                          title: 'Sleep Regeneration',
                          value: '${healthData.sleepHours.toStringAsFixed(1)} h',
                          icon: Icons.nights_stay_rounded,
                          color: const Color(0xFF7B73FF),
                          detail: 'Recommended target window: 7–9 hours',
                          isDark: isDark,
                          bgColor: cardBgColor,
                          borderColor: borderColor,
                        ),
                        const SizedBox(height: 14),
                        _buildMetricCard(
                          context,
                          title: 'Exercise Intensity',
                          value: '${healthData.exerciseMinutes} min',
                          icon: Icons.fitness_center_rounded,
                          color: const Color(0xFFFFB800),
                          detail: 'Active metabolic minutes cataloged today',
                          isDark: isDark,
                          bgColor: cardBgColor,
                          borderColor: borderColor,
                        ),
                        const SizedBox(height: 14),
                        _buildMetricCard(
                          context,
                          title: 'Active Energy Burn',
                          value: '${healthData.calories.toInt()} kcal',
                          icon: Icons.local_fire_department_rounded,
                          color: const Color(0xFFFF5252),
                          detail: 'Dynamic metabolic tracking index total',
                          isDark: isDark,
                          bgColor: cardBgColor,
                          borderColor: borderColor,
                        ),
                      ]),
                    ),
                  ),

                  // Dynamic Bottom Info Pinned Box
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Live Smartwatch Data Stream Active (10s Polling)',
                                style: TextStyle(
                                  color: isDark ? Colors.white38 : Colors.black38, 
                                  fontSize: 11, 
                                  fontWeight: FontWeight.w500
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 3, color: Color(0xFF00B894))),
            error: (err, _) => Center(child: Text('Biometric Sync Error: $err', style: const TextStyle(color: Colors.redAccent))),
          ),
        ),
      ),
    );
  }

  // Large Interactive Hero Card for Primary Fitness Goals
  Widget _buildHeroProgressCard(BuildContext context, int steps, double progress, bool isDark, Color bgColor, Color borderColor) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: borderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'STEP PROGRESS',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: isDark ? Colors.white38 : Colors.black45, letterSpacing: 1.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$steps',
                        style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black87, letterSpacing: -1),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Goal target: 10,000 steps',
                        style: TextStyle(fontSize: 13, color: isDark ? Colors.white60 : Colors.black54),
                      ),
                    ],
                  ),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 84,
                      height: 84,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 10,
                        backgroundColor: isDark ? Colors.white10 : Colors.black.withOpacity(0.1),
                        color: const Color(0xFF00B894),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Icon(Icons.directions_walk_rounded, color: const Color(0xFF00B894), size: 28)
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Refactored frosted card format with refined border lines and padding layout hierarchies
  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String detail,
    required bool isDark,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: isDark ? Colors.white60 : Colors.black54,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        detail,
                        style: TextStyle(
                          color: isDark ? Colors.white38 : Colors.black38,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: isDark ? Colors.white24 : Colors.black.withOpacity(0.24), size: 20)

              ],
            ),
          ),
        ),
      ),
    );
  }
}