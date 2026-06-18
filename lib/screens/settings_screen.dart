import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import '../providers/app_state_providers.dart';
import '../models/grounding_anchor.dart';
import '../utils/theme.dart';
import 'premium_subscription_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Matched visual depth coloring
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
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22, letterSpacing: -0.5)),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark 
                ? [const Color(0xFF0F1319), const Color(0xFF161C24)] 
                : [const Color(0xFFF4F7FA), const Color(0xFFE9EFF5)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            children: [
              // --- GENERAL APP CORE BLOCK ---
              _buildGlassCard(
                context: context,
                bgColor: cardBgColor,
                borderColor: borderColor,
                child: Column(
                  children: [
                    _buildSwitchTile(
                      icon: Icons.dark_mode_rounded,
                      title: 'Dark Mode',
                      value: isDarkMode,
                      onChanged: (_) => ref.read(themeModeProvider.notifier).toggleTheme(),
                    ),
                    Divider(color: borderColor, height: 1),
                    _buildTile(
                      icon: Icons.star_rounded,
                      title: 'Premium Subscription',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PremiumSubscriptionScreen())),
                    ),
                    Divider(color: borderColor, height: 1),
                    _buildTile(
                      icon: Icons.info_rounded,
                      title: 'About Mirror',
                      onTap: () => _showAboutDialog(context),
                    ),
                    Divider(color: borderColor, height: 1),
                    _buildTile(
                      icon: Icons.gavel_rounded,
                      title: 'Terms & Conditions',
                      onTap: () => _showLegalDialog(context, 'Terms & Conditions', _termsText),
                    ),
                    Divider(color: borderColor, height: 1),
                    _buildTile(
                      icon: Icons.privacy_tip_rounded,
                      title: 'Privacy Policy',
                      onTap: () => _showLegalDialog(context, 'Privacy Policy', _privacyText),
                    ),
                    Divider(color: borderColor, height: 1),
                    _buildTile(
                      icon: Icons.info_outline_rounded,
                      title: 'Version Info',
                      onTap: () => _showVersionDialog(context),
                    ),
                    Divider(color: borderColor, height: 1),
                    _buildTile(
                      icon: Icons.delete_outline_rounded,
                      title: 'Clear Local Data',
                      textColor: Colors.redAccent,
                      iconColor: Colors.redAccent,
                      onTap: () => _confirmClearData(context, ref),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
// --- GROUNDING ANCHORS MANAGEMENT SECTION ---
Text(
  'GROUNDING ANCHORS',
  style: TextStyle(
    fontSize: 11, 
    fontWeight: FontWeight.w800, 
    letterSpacing: 1.5, 
    color: isDark ? Colors.white38 : Colors.black45
  ),
),
const SizedBox(height: 10),
_buildGlassCard(
  context: context,
  bgColor: cardBgColor,
  borderColor: borderColor,
  child: Consumer(
    builder: (context, ref, child) {
      final anchors = ref.watch(groundingAnchorsProvider);
      return Column(
        children: [
          ...anchors.map((anchor) => Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB800).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.favorite_rounded, color: Color(0xFFFFB800), size: 20),
                ),
                title: Text(
                  'Anchor: ${anchor.lovedOneName}', 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)
                ),
                subtitle: Text(
                  'Pet: ${anchor.pet} • Food: ${anchor.comfortFood}',
                  style: TextStyle(fontSize: 12, color: isDark ? Colors.white38 : Colors.black38)
                ),
                trailing: Icon(
                  Icons.edit_note_rounded, 
                  color: isDark ? Colors.white.withOpacity(0.35) : Colors.black.withOpacity(0.35),
                ), // ✅ FIXED: Parenthesis properly closes the Icon right here
                onTap: () => _openAnchorEditorDialog(context, ref, anchor),
              ),
              if (anchor != anchors.last) Divider(color: borderColor, height: 1),
            ],
          )),
          Divider(color: borderColor, height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF00B894).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.add_rounded, color: Color(0xFF00B894), size: 20),
            ),
            title: const Text('Add Grounding Matrix Set', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            onTap: () => _openAnchorEditorDialog(context, ref, null),
          )
        ],
      );
    },
  ),
),

              const SizedBox(height: 24),
              
              // --- SUPPORT & LEGAL PROTECTION ---
              _buildGlassCard(
                context: context,
                bgColor: cardBgColor,
                borderColor: borderColor,
                child: Column(
                  children: [
                    _buildTile(
                      icon: Icons.feedback_rounded,
                      title: 'Send Feedback',
                      onTap: () {},
                    ),
                    Divider(color: borderColor, height: 1),
                    _buildTile(
                      icon: Icons.shield_rounded,
                      title: 'Data Protection (GDPR)',
                      onTap: () => _showLegalDialog(context, 'GDPR Compliance', _gdprText),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCard({required BuildContext context, required Color bgColor, required Color borderColor, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: borderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: child,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({required IconData icon, required String title, required bool value, required Function(bool) onChanged}) {
    return SwitchListTile(
      secondary: Icon(icon, size: 22),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      value: value,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }

  Widget _buildTile({
    required IconData icon, 
    required String title, 
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, size: 22, color: iconColor),
      title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
      trailing: Icon(Icons.chevron_right_rounded, size: 20, color: iconColor?.withOpacity(0.5)),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }

  void _openAnchorEditorDialog(BuildContext context, WidgetRef ref, GroundingAnchor? existing) {
    final petCtrl = TextEditingController(text: existing?.pet ?? '');
    final nameCtrl = TextEditingController(text: existing?.lovedOneName ?? '');
    final phoneCtrl = TextEditingController(text: existing?.lovedOnePhone ?? '');
    final foodCtrl = TextEditingController(text: existing?.comfortFood ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Create Strategy Profile' : 'Modify Anchor Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Loved One Name')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Contact Phone Number'), keyboardType: TextInputType.phone),
              TextField(controller: petCtrl, decoration: const InputDecoration(labelText: 'Pet Companion Name/Type')),
              TextField(controller: foodCtrl, decoration: const InputDecoration(labelText: 'Preferred Comfort Food/Drink')),
            ],
          ),
        ),
        actions: [
          if (existing != null && existing.id != 'default')
            TextButton(
              onPressed: () {
                ref.read(groundingAnchorsProvider.notifier).deleteAnchor(existing.id);
                Navigator.pop(context);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
            ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final target = GroundingAnchor(
                id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                pet: petCtrl.text.isEmpty ? 'Cat' : petCtrl.text,
                lovedOneName: nameCtrl.text.isEmpty ? 'Mom' : nameCtrl.text,
                lovedOnePhone: phoneCtrl.text,
                comfortFood: foodCtrl.text.isEmpty ? 'Chai' : foodCtrl.text,
              );
              ref.read(groundingAnchorsProvider.notifier).saveAnchor(target);
              Navigator.pop(context);
            },
            child: const Text('Save Framework'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Mirror'),
        content: const Text(
          'Bio‑feedback stress management app\n'
          'Version 1.0.0\n'
          '© 2026 Mirror Health\n\n'
          'All biometric layers are processed completely on-device for total infrastructure isolation and user privacy.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  void _showLegalDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Text(content, style: const TextStyle(fontSize: 13, height: 1.5)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showVersionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Version Matrix'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Core Platform: Mirror'),
            SizedBox(height: 4),
            Text('Version: 1.0.0', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Build Revision: #100'),
            SizedBox(height: 12),
            Text('Storage Subsystem: Isolated Local Hive NoSQL Database Engine Instance', style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  void _confirmClearData(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear all records?'),
        content: const Text('This will permanently wipe your biological stress telemetry history logs, milestone achievements, and grounding anchor matrices.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear Sandbox', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      // Execute global state controller cleanup routines across all Providers
      await clearAllLocalData(ref);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All localized bio-telemetry datasets and anchor settings have been flushed.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Legal texts
  static const String _termsText = '''
Terms & Conditions for Mirror App

Last updated: June 2026

1. Acceptance of Terms
By using Mirror, you agree to these Terms.

2. Use of App
You may use Mirror solely for personal, non‑commercial purposes. You must not misuse the app or interfere with its operation.

3. User Data
You are responsible for any content you input. We do not store your data on our servers – all data remains locally on your device.

4. Disclaimer
Mirror is not a medical device and does not replace professional medical advice. Always consult a qualified healthcare provider.

5. Limitation of Liability
We are not liable for any damages arising from your use of the app.

6. Governing Law
These Terms are governed by the laws of Ireland and the European Union.

7. Contact
For questions, please contact support@mirrorapp.ie
''';

  static const String _privacyText = '''
Privacy Policy for Mirror App

Last updated: June 2026

1. Information We Collect
Mirror does not collect, store, or transmit any personal data to external servers. All health, stress, and reflection data remain solely on your device.

2. Permissions
Mirror may request permissions (e.g., HealthKit, Health Connect) only to provide core biometric features. You can revoke these at any time in your device settings.

3. Third‑Party Services
Mirror uses third‑party libraries (e.g., Flutter plugins) that may collect anonymised usage data. Please refer to their respective privacy policies.

4. Data Security
Since all data is local, security depends on your device’s built‑in protections.

5. Contact
For privacy concerns, email privacy@mirrorapp.ie
''';

  static const String _gdprText = '''
GDPR Compliance Statement

Mirror complies with the General Data Protection Regulation (GDPR) (EU) 2016/679.

- Data Controller: You, the user, as all data is processed locally.
- Data Processor: None; we do not process data on our servers.
- Lawful Basis: Consent (you grant permissions) and legitimate interest (providing the service).
- Data Transfers: No data is transferred outside your device.
- Data Retention: Data persists only as long as you keep the app installed.
- User Rights: You may access, rectify, or delete your data at any time via the app or by clearing local storage.

For any GDPR-related queries, contact us at gdpr@mirrorapp.ie
''';
}