import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/theme.dart';
import '../widgets/glass_card.dart';

class PremiumSubscriptionScreen extends StatelessWidget {
  const PremiumSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF171B22), Color(0xFF0A0F14)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.diamond_rounded, size: 76, color: MirrorTheme.calmTeal),
                const SizedBox(height: 16),
                const Text(
                  'MIRROR PREMIUM',
                  style: TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 3),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Deeper Biofeedback Insights & Voice AI Interventions',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                _buildFeatureRow('Autonomous Deep Voice Diagnostics Mode'),
                _buildFeatureRow('Predictive Stress Event Windows via HRV Logs'),
                _buildFeatureRow('High-Fidelity Virtual Interactive Environments'),
                _buildFeatureRow('Direct Priority Context Clinical Routing Access'),
                const Spacer(),
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  customColor: Colors.white.withOpacity(0.06),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Premium Subscription Pass', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          SizedBox(height: 4),
                          Text('€9.99 / Monthly Tier Billing', style: TextStyle(color: Colors.white60, fontSize: 13)),
                        ],
                      ),
                      Text('7-Days Trial', style: TextStyle(color: MirrorTheme.calmTeal, fontWeight: FontWeight.w800, fontSize: 15))
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MirrorTheme.calmTeal,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sandbox ecosystem routing simulation successful.')),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('Initiate Apple Pay Authentication', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureRow(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline_rounded, color: MirrorTheme.calmTeal, size: 22),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: const TextStyle(color: const Color(0xFFEDEDED), fontSize: 15))),
        ],
      ),
    );
  }
}