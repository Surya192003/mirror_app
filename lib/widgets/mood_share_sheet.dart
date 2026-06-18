import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;

class MoodShareSheet extends StatelessWidget {
  final String activeMood;
  final String activeLevel;
  final String contextNote;

  const MoodShareSheet({
    super.key,
    required this.activeMood,
    required this.activeLevel,
    required this.contextNote,
  });

  String _generateShareText() {
    return "🌐 Mirror App - Mood Check-In\n"
        "Current State: $activeMood\n"
        "Intensity Level: $activeLevel\n"
        "Context Note: $contextNote\n"
        "Timestamp: ${DateTime.now().toString().substring(11, 16)}";
  }

  @override
  Widget build(BuildContext context) {
    final String shareString = _generateShareText();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.black.withOpacity(0.85) : Colors.white.withOpacity(0.85);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A24).withOpacity(0.95) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Share Current Status',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E262F),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Copy or transmit your current mental state telemetry matrix to an anchor support line contact.',
              style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Glass preview card
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPreviewRow(isDark, 'Mood Status', activeMood),
                      const Divider(color: Colors.white10, height: 20),
                      _buildPreviewRow(isDark, 'Intensity', activeLevel, color: Colors.orangeAccent),
                      const Divider(color: Colors.white10, height: 20),
                      _buildPreviewRow(isDark, 'Context Link', contextNote),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.white : const Color(0xFF1E262F),
                      side: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 20),
                    label: const Text('Copy Metrics'),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: shareString));
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('⚡ Metrics payload copied to clipboard!'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Color(0xFF2E7D32),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? Colors.white : const Color(0xFF1E262F),
                      foregroundColor: isDark ? Colors.black : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 20),
                    label: const Text('Broadcast'),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Simulating anchor broadcast matrix...'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewRow(bool isDark, String label, String value, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white38 : Colors.black45,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              color: color ?? (isDark ? Colors.white : const Color(0xFF1E262F)),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}