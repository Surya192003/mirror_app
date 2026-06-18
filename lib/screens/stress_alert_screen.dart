import '../providers/app_state_providers.dart' hide stressStreamProvider; 
import '../providers/health_provider.dart'; // ✅ This will now cleanly supply the master stream
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import '../utils/theme.dart';
// ✅ REMOVED: Redundant duplicate app_state_providers import that was breaking your namespace hide rule
import '../models/grounding_anchor.dart';
import 'ai_assistant_screen.dart';
import '../widgets/cute_video_player.dart';
import '../widgets/loved_one_message.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/mood_share_sheet.dart';

class StressAlertScreen extends ConsumerStatefulWidget {
  const StressAlertScreen({super.key});

  @override
  ConsumerState<StressAlertScreen> createState() => _StressAlertScreenState();
}

class _StressAlertScreenState extends ConsumerState<StressAlertScreen> {
  @override
  Widget build(BuildContext context) {
    final stressAsync = ref.watch(stressStreamProvider); // ✅ Reactive tracking works perfectly here!
    final historyAsync = ref.watch(historyRecordsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final anchorsList = ref.watch(groundingAnchorsProvider);
    
    final activeAnchor = anchorsList.isNotEmpty 
        ? anchorsList.first 
        : GroundingAnchor(
            id: 'default', 
            pet: 'Cat', 
            lovedOneName: 'Mom', 
            lovedOnePhone: '', 
            comfortFood: 'Chai',
          );

    return Scaffold(
      body: Container(
        decoration: MirrorTheme.stressGradient(),
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                title: const Text('SOS Down Regulation', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.5)),
                centerTitle: true,
                leading: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        const Text(
                          'Take a deep breath.',
                          style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w300, letterSpacing: -0.5),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Choose an instant therapeutic bio-response path strategy below.',
                          style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 15, height: 1.4, fontWeight: FontWeight.w400),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 36),

                        _buildActionCard(
                          context,
                          icon: Icons.share_location_rounded,
                          title: 'Share Current Status',
                          subtitle: 'Broadcast your current mood matrix with a trusted contact.',
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => const MoodShareSheet(
                                activeMood: '😰 Overwhelmed',
                                activeLevel: 'High',
                                contextNote: 'Triggered SOS Regulation Module.',
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        _buildActionCard(
                          context,
                          icon: Icons.play_circle_fill_rounded,
                          title: 'Stream Cute ${activeAnchor.pet} Video',
                          subtitle: 'Instant hit of dopamine & distraction therapy.',
                          onTap: () {
                            ref.read(achievementProvider.notifier).triggerUnlock('video_10');
                            ref.read(achievementProvider.notifier).triggerUnlock('first_calm');
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const CuteVideoPlayer()));
                          },
                        ),
                        const SizedBox(height: 16),

                        _buildActionCard(
                          context,
                          icon: Icons.sms_rounded,
                          title: 'Secure Message ${activeAnchor.lovedOneName}',
                          subtitle: 'Instantly notify your chosen anchor support line.',
                          onTap: () {
                            ref.read(achievementProvider.notifier).triggerUnlock('message_5');
                            ref.read(achievementProvider.notifier).triggerUnlock('first_calm');
                            LovedOneMessage.launchSMS(
                              activeAnchor.lovedOnePhone, 
                              "Hey ${activeAnchor.lovedOneName}, I'm feeling a bit anxious and wanted to connect.",
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        _buildActionCard(
                          context,
                          icon: Icons.local_activity_rounded,
                          title: 'Locate ${activeAnchor.comfortFood} Nearby',
                          subtitle: 'Map interface navigation to routing safety.',
                          onTap: () {
                            ref.read(achievementProvider.notifier).triggerUnlock('first_calm');
                            RestaurantCard.launchMap(activeAnchor.comfortFood);
                          },
                        ),
                        const SizedBox(height: 44),

                        GestureDetector(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const AiAssistantScreen()));
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(40),
                              border: Border.all(color: Colors.white.withOpacity(0.25)),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(40),
                              child: BackdropFilter(
                                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(Icons.support_agent_rounded, color: Colors.white, size: 22),
                                      SizedBox(width: 12),
                                      Text(
                                        'Engage Companion AI',
                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: -0.2),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, {required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.11),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            title: Text(
              title,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: -0.1),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                subtitle,
                style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 13, height: 1.2),
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 14),
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
          ),
        ),
      ),
    );
  }
}