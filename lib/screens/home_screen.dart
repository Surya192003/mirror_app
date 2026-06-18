import '../providers/app_state_providers.dart' hide stressStreamProvider;
import '../providers/health_provider.dart';
import '../screens/shared_data_screen.dart';
import '../models/stress_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import '../utils/stress_analyzer.dart';
import '../utils/theme.dart';
import 'stress_alert_screen.dart';
import 'ai_assistant_screen.dart';
import 'voice_mode_screen.dart';
import 'daily_reflection_screen.dart';
import 'premium_subscription_screen.dart';
import '../screens/health_dashboard_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2400),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stressAsync = ref.watch(stressStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.black.withOpacity(0.82) : Colors.white.withOpacity(0.82);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Mirror',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5, fontSize: 20),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, size: 22),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiAssistantScreen())),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          final dynamicOffset = _pulseAnimation.value * 0.08;
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(topLeft.dx - dynamicOffset, topLeft.dy + dynamicOffset),
                end: Alignment(bottomRight.dx + dynamicOffset, bottomRight.dy - dynamicOffset),
                colors: isDark
                    ? [const Color(0xFF090D12), const Color(0xFF161C26)]
                    : [const Color(0xFFF0F3F8), const Color(0xFFF9FAFD)],
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: stressAsync.when(
                    data: (data) {
                      final level = StressAnalyzer.analyze(data);
                      final levelText = level.toString().split('.').last;
                      final isHigh = level == StressLevel.high;
                      final color = isHigh ? MirrorTheme.alertRed : MirrorTheme.calmTeal;

                      return Column(
                        children: [
                          AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              final softScale = 1.0 + (_pulseAnimation.value * (isHigh ? 0.025 : 0.012));
                              return Transform.scale(scale: softScale, child: child);
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(32),
                              child: BackdropFilter(
                                filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(32),
                                    border: Border.all(
                                      color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: color.withOpacity(isDark ? 0.12 : 0.06),
                                        blurRadius: 30,
                                        offset: const Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                                  child: Column(
                                    children: [
                                      Text(
                                        'CURRENT STRESS',
                                        style: TextStyle(
                                          fontSize: 11,
                                          letterSpacing: 1.5,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white54 : Colors.black45,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        levelText.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 38,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -1,
                                          color: color,
                                          shadows: [
                                            Shadow(
                                              color: color.withOpacity(0.35),
                                              blurRadius: 12 + (_pulseAnimation.value * 6),
                                            )
                                          ],
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: data.isRealData ? Colors.green.withOpacity(0.15) : Colors.grey.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          data.isRealData ? '● Live' : '○ Mock',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: data.isRealData ? Colors.green : Colors.grey,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          _buildMetricChip('HRV', '${data.hrv.toStringAsFixed(1)} ms', isDark),
                                          const SizedBox(width: 8),
                                          _buildMetricChip('GSR', '${data.gsr.toStringAsFixed(1)} µS', isDark),
                                          const SizedBox(width: 8),
                                          _buildMetricChip('Temp', '${data.temp.toStringAsFixed(1)} °C', isDark),
                                        ],
                                      ),
                                      const SizedBox(height: 24),
                                      _buildActionButton(
                                        context: context,
                                        label: 'Emergency Calm Down',
                                        icon: Icons.warning_rounded,
                                        color: MirrorTheme.alertRed,
                                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StressAlertScreen())),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      );
                    },
                    loading: () => _buildLoadingCard(bgColor, isDark),
                    error: (e, _) => _buildErrorCard(bgColor, e.toString(), isDark),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.15,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final items = [
                        {'title': 'AI Assistant', 'icon': Icons.support_agent, 'color': const Color(0xFF6366F1), 'screen': const AiAssistantScreen()},
                        {'title': 'Voice Mode', 'icon': Icons.mic, 'color': const Color(0xFF10B981), 'screen': const VoiceModeScreen()},
                        // ✅ FIXED: Removed 'const' expression bottleneck from the line below
                        {'title': 'Health Metrics', 'icon': Icons.favorite, 'color': const Color(0xFFEF4444), 'screen': const HealthDashboardScreen()},
                        {'title': 'Daily Reflection', 'icon': Icons.edit_note, 'color': const Color(0xFFF59E0B), 'screen': const DailyReflectionScreen()},
                        {'title': 'Shared Matrix', 'icon': Icons.share, 'color': const Color(0xFF6C63FF), 'screen': const SharedDataScreen()},
                        {'title': 'Premium', 'icon': Icons.star, 'color': const Color(0xFFEC4899), 'screen': const PremiumSubscriptionScreen()},
                      ];
                      final item = items[index];
                      return _buildGlassGridTile(
                        title: item['title'] as String,
                        icon: item['icon'] as IconData,
                        color: item['color'] as Color,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => item['screen'] as Widget)),
                        isDark: isDark,
                      );
                    },
                    childCount: 6,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ),
      ),
    );
  }

  static const topLeft = Offset(-1.0, -1.0);
  static const bottomRight = Offset(1.0, 1.0);

  Widget _buildLoadingCard(Color bgColor, bool isDark) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
      ),
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }

  Widget _buildErrorCard(Color bgColor, String error, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: MirrorTheme.alertRed),
          const SizedBox(height: 8),
          Text(error, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildMetricChip(String label, String value, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.01)),
      ),
      child: Text(
        '$label • $value',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.black87),
      ),
    );
  }

  Widget _buildActionButton({required BuildContext context, required String label, required IconData icon, required Color color, required VoidCallback onTap}) {
    return StatefulBuilder(
      builder: (context, setBtnState) {
        bool isBtnPressed = false;
        return GestureDetector(
          onTapDown: (_) {
            HapticFeedback.mediumImpact();
            setBtnState(() => isBtnPressed = true);
          },
          onTapUp: (_) => setBtnState(() => isBtnPressed = false),
          onTapCancel: () => setBtnState(() => isBtnPressed = false),
          onTap: onTap,
          child: AnimatedScale(
            scale: isBtnPressed ? 0.96 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 6))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: -0.2)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGlassGridTile({required String title, required IconData icon, required Color color, required VoidCallback onTap, required bool isDark}) {
    return StatefulBuilder(
      builder: (context, setTileState) {
        bool isTilePressed = false;
        return GestureDetector(
          onTapDown: (_) {
            HapticFeedback.selectionClick();
            setTileState(() => isTilePressed = true);
          },
          onTapUp: (_) => setTileState(() => isTilePressed = false),
          onTapCancel: () => setTileState(() => isTilePressed = false),
          onTap: onTap,
          child: AnimatedScale(
            scale: isTilePressed ? 0.95 : 1.0,
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOutCubic,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.04) : Colors.white.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03)),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedScale(
                        scale: isTilePressed ? 0.90 : 1.0,
                        duration: const Duration(milliseconds: 100),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
                          child: Icon(icon, size: 28, color: color),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark ? const Color(0xFFEDEDED) : Colors.black87,
                          letterSpacing: -0.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}