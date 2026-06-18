import '../providers/app_state_providers.dart' hide stressStreamProvider;
import '../providers/health_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'package:qr_flutter/qr_flutter.dart';
// ✅ FIXED: Removed duplicate 'app_state_providers.dart' and 'health_provider.dart' imports from here
import '../models/stress_data.dart';
import '../models/shared_data_payload.dart';
import '../utils/stress_analyzer.dart';
import '../utils/theme.dart';
import 'shared_data_scanner_screen.dart';

class SharedDataScreen extends ConsumerStatefulWidget {
  const SharedDataScreen({super.key});

  @override
  ConsumerState<SharedDataScreen> createState() => _SharedDataScreenState();
}

class _SharedDataScreenState extends ConsumerState<SharedDataScreen> {
  bool _shareBiometrics = true;
  bool _shareNote = true;
  bool _shareLocation = true;

  @override
  Widget build(BuildContext context) {
    final stressAsync = ref.watch(stressStreamProvider);
    final historyAsync = ref.watch(historyRecordsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.black.withOpacity(0.88) : Colors.white.withOpacity(0.88);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Shared Matrix', style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: -0.5)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SharedDataScannerScreen())),
            tooltip: 'Scan friend\'s QR code',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark ? [const Color(0xFF0A0F14), const Color(0xFF1A1F2A)] : [const Color(0xFFEFF3F8), const Color(0xFFF9FAFD)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: stressAsync.when(
              data: (data) {
                final level = StressAnalyzer.analyze(data);
                final levelText = level.toString().split('.').last;
                final recentNote = historyAsync.value?.isNotEmpty == true
                    ? historyAsync.value!.last.note
                    : 'No recent reflection.';
                final payload = SharedDataPayload(
                  stateLabel: levelText,
                  hrv: data.hrv,
                  gsr: data.gsr,
                  temp: data.temp,
                  recentNote: recentNote,
                  latitude: data.latitude,
                  longitude: data.longitude,
                  shareBiometrics: _shareBiometrics,
                  shareNote: _shareNote,
                  shareLocation: _shareLocation,
                );
                return _buildContent(context, payload, bgColor, isDark);
              },
              loading: () => const Center(child: CircularProgressIndicator.adaptive()),
              error: (e, _) => Center(child: Text('Error validating parameters: $e')),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, SharedDataPayload payload, Color bgColor, bool isDark) {
    final jsonPayload = payload.toJson();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // QR Code Display Matrix
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(20),
                color: Colors.white,
                child: QrImageView(
                  data: jsonPayload,
                  version: QrVersions.auto,
                  size: 200,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Colors.black,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Payload preview glass-card architecture
          ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.04)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Broadcast Payload',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: -0.2),
                    ),
                    const SizedBox(height: 16),
                    _buildDataRow('State', payload.stateLabel.toUpperCase(), isDark),
                    if (payload.shareBiometrics) ...[
                      _buildDataRow('HRV', '${payload.hrv.toStringAsFixed(1)} ms', isDark),
                      _buildDataRow('GSR', '${payload.gsr.toStringAsFixed(1)} µS', isDark),
                      _buildDataRow('Temperature', '${payload.temp.toStringAsFixed(1)} °C', isDark),
                    ],
                    if (payload.shareNote)
                      _buildDataRow('Recent Note', payload.recentNote, isDark, isLongText: true),
                    if (payload.shareLocation && payload.latitude != null && payload.longitude != null)
                      _buildDataRow('Location', '${payload.latitude!.toStringAsFixed(4)}, ${payload.longitude!.toStringAsFixed(4)}', isDark),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 36),
          const Text(
            'Privacy Control Structures',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3),
          ),
          const SizedBox(height: 16),
          _buildToggle(
            title: 'Share Biometrics',
            value: _shareBiometrics,
            onChanged: (val) => setState(() => _shareBiometrics = val),
          ),
          const SizedBox(height: 12),
          _buildToggle(
            title: 'Share Reflection Note',
            value: _shareNote,
            onChanged: (val) => setState(() => _shareNote = val),
          ),
          const SizedBox(height: 12),
          _buildToggle(
            title: 'Share Location Coordinates',
            value: _shareLocation,
            onChanged: (val) => setState(() => _shareLocation = val),
          ),
          const SizedBox(height: 36),
          GestureDetector(
            onTapDown: (_) => HapticFeedback.mediumImpact(),
            onTap: () {
              Clipboard.setData(ClipboardData(text: jsonPayload));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Payload encrypted & copied to clipboard')),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [MirrorTheme.calmTeal, Color(0xFF6C63FF)]),
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(color: MirrorTheme.calmTeal.withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 8)),
                ],
              ),
              child: const Text(
                'Copy Payload & Share QR Code',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -0.2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(String label, String value, bool isDark, {bool isLongText = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: isLongText ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(color: isDark ? Colors.white38 : Colors.black45, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle({required String title, required bool value, required void Function(bool) onChanged}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        Switch.adaptive(value: value, onChanged: onChanged, activeColor: MirrorTheme.calmTeal),
      ],
    );
  }
}