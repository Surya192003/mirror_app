import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import '../providers/app_state_providers.dart';
import '../widgets/glass_card.dart';
import '../utils/theme.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  int _activeFilterIndex = 0; // 0 = All, 1 = Unlocked, 2 = Locked

  // Expanded, richly gamified local-first achievement vault
  final List<Map<String, dynamic>> _achievementLibrary = [
    {
      'id': 'first_calm',
      'title': 'First Regulation Sync',
      'desc': 'Successfully engaged state regulation matrix protocols.',
      'icon': '🛡️',
      'category': 'Calm',
    },
    {
      'id': 'reflection_1',
      'title': 'Cognitive Alignment',
      'desc': 'Logged a subjective end-of-day re-framing sequence.',
      'icon': '📝',
      'category': 'Reflection',
    },
    {
      'id': 'reflection_streak_3',
      'title': 'Tri-Linear Reflection',
      'desc': 'Maintain a 3-day local cognitive reflection ledger streak.',
      'icon': '🔥',
      'category': 'Reflection',
    },
    {
      'id': 'ai_companion_5',
      'title': 'Synaptic Resonance',
      'desc': 'Exchanged 5 or more context messages with the local AI Assistant.',
      'icon': '🧠',
      'category': 'AI',
    },
    {
      'id': 'video_10',
      'title': 'Dopamine Loop Hit',
      'desc': 'Used external video mitigation interfaces under distress.',
      'icon': '📺',
      'category': 'Mitigation',
    },
    {
      'id': 'emergency_calm_3',
      'title': 'Vagus Nerve Reset',
      'desc': 'Triggered the Emergency Calm system during high stress anomalies.',
      'icon': '⚡',
      'category': 'Calm',
    },
    {
      'id': 'metrics_explorer',
      'title': 'Biometric Sentinel',
      'desc': 'Inspected the granular Health Metrics timeline charts.',
      'icon': '📊',
      'category': 'Metrics',
    },
    {
      'id': 'message_5',
      'title': 'Secure Link Connection',
      'desc': 'Successfully broadcasted distress vectors to a safe guardian routing.',
      'icon': '🤝',
      'category': 'Social',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final awardsAsync = ref.watch(achievementProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Framework Seals', 
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5, fontSize: 20)
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: MirrorTheme.calmGradient(context),
        child: SafeArea(
          bottom: false,
          child: awardsAsync.when(
            data: (unlockedIds) {
              // Filtering computation logic on client side
              final filteredBadges = _achievementLibrary.where((badge) {
                final isUnlocked = unlockedIds.contains(badge['id']);
                if (_activeFilterIndex == 1) return isUnlocked;
                if (_activeFilterIndex == 2) return !isUnlocked;
                return true;
              }).toList();

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Interactive Interactive Filter Segment Control
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      child: _buildFilterTabs(unlockedIds.length, isDark),
                    ),
                  ),

                  // Interactive Scrollable List
                  filteredBadges.isEmpty
                      ? const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text(
                              'No seals found in this classification.',
                              style: TextStyle(fontSize: 14, color: Colors.white38),
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final badge = filteredBadges[index];
                                final isUnlocked = unlockedIds.contains(badge['id']);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _buildAnimatedBadgeRow(badge, isUnlocked, isDark),
                                );
                              },
                              childCount: filteredBadges.length,
                            ),
                          ),
                        ),
                  const SliverToBoxAdapter(child: SizedBox(height: 40)),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
            error: (err, _) => Center(
              child: Text(
                'Error rendering seals matrix: $err',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Sliding Filter Controls Module
  Widget _buildFilterTabs(int unlockedCount, bool isDark) {
    final totalCount = _achievementLibrary.length;
    final tabs = [
      'All ($totalCount)', 
      'Unlocked ($unlockedCount)', 
      'Locked (${totalCount - unlockedCount})'
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(isDark ? 0.25 : 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = _activeFilterIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _activeFilterIndex = index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? (isDark ? Colors.white.withOpacity(0.12) : Colors.white) 
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected && !isDark
                      ? [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Center(
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected 
                          ? (isDark ? Colors.white : Colors.black87) 
                          : (isDark ? Colors.white38 : Colors.black45),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // Interactive, Tactile Card Row Container
  Widget _buildAnimatedBadgeRow(Map<String, dynamic> badge, bool isUnlocked, bool isDark) {
    return StatefulBuilder(
      builder: (context, setRowState) {
        bool isPressed = false;

        return GestureDetector(
          onTapDown: (_) {
            if (isUnlocked) {
              HapticFeedback.selectionClick();
            } else {
              HapticFeedback.heavyImpact(); // Give the locked rows a physical "heavy/stuck" drag resistance profile
            }
            setRowState(() => isPressed = true);
          },
          onTapUp: (_) => setRowState(() => isPressed = false),
          onTapCancel: () => setRowState(() => isPressed = false),
          onTap: () {
            // Optional: You could show a specialized dialog summary detailing how to earn it on tap!
          },
          child: AnimatedScale(
            scale: isPressed ? 0.97 : 1.0,
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOutCubic,
            child: Opacity(
              opacity: isUnlocked ? 1.0 : 0.65,
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                customColor: isUnlocked 
                    ? null 
                    : (isDark ? Colors.black.withOpacity(0.3) : Colors.white.withOpacity(0.3)),
                child: Row(
                  children: [
                    // Dynamic Badge Shield Wrapper
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: isUnlocked 
                            ? MirrorTheme.calmTeal.withOpacity(isDark ? 0.15 : 0.1) 
                            : Colors.black.withOpacity(0.05),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isUnlocked 
                              ? MirrorTheme.calmTeal.withOpacity(0.3) 
                              : Colors.transparent,
                          width: 1.5,
                        )
                      ),
                      child: Center(
                        child: Text(
                          badge['icon']!,
                          style: TextStyle(
                            fontSize: 28, 
                            shadows: isUnlocked ? [
                              Shadow(color: MirrorTheme.calmTeal.withOpacity(0.4), blurRadius: 8)
                            ] : null
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Core Copy Elements
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                badge['title']!,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            badge['desc']!,
                            style: TextStyle(
                              fontSize: 12, 
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white54 : Colors.black54,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Semantic End Cap State indicator
                    Icon(
                      isUnlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
                      size: 20,
                      color: isUnlocked ? MirrorTheme.calmTeal : (isDark ? Colors.white24 : Colors.black26),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    );
  }
}