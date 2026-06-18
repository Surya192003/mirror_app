import 'services/health_aggregator_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'utils/theme.dart';
import 'providers/app_state_providers.dart';
import 'screens/home_screen.dart';
import 'screens/stress_history_screen.dart';
import 'screens/achievements_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stress_alert_screen.dart';
import 'providers/health_provider.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  runApp(const ProviderScope(child: MirrorApp()));
}

class MirrorApp extends ConsumerWidget {
  const MirrorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Mirror',
      debugShowCheckedModeBanner: false,
      theme: MirrorTheme.lightTheme,
      darkTheme: MirrorTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> with TickerProviderStateMixin {
  int _currentIndex = 0;
  int? _pressedTabIndex;

  final List<Widget> _screens = [
    const HomeScreen(),
    const StressHistoryScreen(),
    const AchievementsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark ? const Color(0xFF131822).withOpacity(0.75) : Colors.white.withOpacity(0.75);

    // Matches your exact native icons, now setup for fluid movement
    final tabItems = [
      {'icon': Icons.spa_outlined, 'activeIcon': Icons.spa, 'label': 'Calm'},
      {'icon': Icons.analytics_outlined, 'activeIcon': Icons.analytics, 'label': 'Analytics'},
      {'icon': Icons.emoji_events_outlined, 'activeIcon': Icons.emoji_events, 'label': 'Badges'},
      {'icon': Icons.settings_outlined, 'activeIcon': Icons.settings, 'label': 'Profile'},
    ];

    return Scaffold(
      extendBody: true, // Content flows behind our glass floating bar seamlessly
      body: Stack(
        children: [
          // Screen Switcher
          Positioned.fill(
            child: IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
          ),

          // EMIL KOWALSKI INSPIRED FLOATING FLUID BAR
          Positioned(
            left: 24,
            right: 24,
            bottom: MediaQuery.of(context).padding.bottom + 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  height: 72,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: barBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double totalWidth = constraints.maxWidth;
                      final double tabWidth = totalWidth / tabItems.length;

                      return Stack(
                        children: [
                          // Smooth Sliding Pill Canvas Indicator
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.elasticOut, // Physical "springy" snap motion
                            left: _currentIndex * tabWidth,
                            width: tabWidth,
                            top: 0,
                            bottom: 0,
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
                                ),
                              ),
                            ),
                          ),

                          // Touch Interaction Layer
                          Row(
                            children: List.generate(tabItems.length, (index) {
                              final isSelected = _currentIndex == index;
                              final isPressed = _pressedTabIndex == index;

                              return Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTapDown: (_) {
                                    HapticFeedback.lightImpact(); // Instant touch confirmation
                                    setState(() => _pressedTabIndex = index);
                                  },
                                  onTapUp: (_) => setState(() => _pressedTabIndex = null),
                                  onTapCancel: () => setState(() => _pressedTabIndex = null),
                                  onTap: () {
                                    setState(() => _currentIndex = index);
                                  },
                                  child: AnimatedScale(
                                    scale: isPressed ? 0.90 : (isSelected ? 1.05 : 1.0),
                                    duration: const Duration(milliseconds: 120),
                                    curve: Curves.easeOutCubic,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          isSelected
                                              ? tabItems[index]['activeIcon'] as IconData
                                              : tabItems[index]['icon'] as IconData,
                                          color: isSelected
                                              ? MirrorTheme.calmTeal
                                              : (isDark ? Colors.white38 : Colors.black38),
                                          size: isSelected ? 24 : 22,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          tabItems[index]['label'] as String,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                            color: isSelected
                                                ? (isDark ? Colors.white : Colors.black87)
                                                : (isDark ? Colors.white38 : Colors.black38),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}