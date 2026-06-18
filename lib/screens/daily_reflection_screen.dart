import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import '../providers/app_state_providers.dart';
import '../models/stress_record.dart';
import '../widgets/mood_share_sheet.dart';

class DailyReflectionScreen extends ConsumerStatefulWidget {
  const DailyReflectionScreen({super.key});

  @override
  ConsumerState<DailyReflectionScreen> createState() => _DailyReflectionScreenState();
}

class _DailyReflectionScreenState extends ConsumerState<DailyReflectionScreen> {
  final _noteController = TextEditingController();
  String _selectedMood = '🙂 Good';
  String _selectedLevel = 'Moderate';

  final List<String> _moods = ['😌 Calm', '🙂 Good', '😐 Neutral', '😰 Anxious', '😡 Stressed'];
  final List<String> _levels = ['Low', 'Moderate', 'High'];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveReflection() async {
    final record = StressRecord(
      timestamp: DateTime.now(),
      level: _selectedLevel,
      note: _noteController.text.trim().isEmpty ? 'Daily reflection' : _noteController.text,
      mood: _selectedMood,
    );
    await ref.read(historyRecordsProvider.notifier).addRecord(record);
    await ref.read(achievementProvider.notifier).triggerUnlock('reflection_1');

    if (mounted) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => MoodShareSheet(
          activeMood: _selectedMood,
          activeLevel: _selectedLevel,
          contextNote: _noteController.text.trim(),
        ),
      ).then((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cognitive ledger entry updated.')),
          );
          Navigator.pop(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.black.withOpacity(0.82) : Colors.white.withOpacity(0.82);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Daily Reflection', 
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5, fontSize: 20)
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark 
                ? [const Color(0xFF090D12), const Color(0xFF161C26)] 
                : [const Color(0xFFF3F5F9), const Color(0xFFFDFEFE)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFF59E0B).withOpacity(isDark ? 0.08 : 0.04),
                          blurRadius: 32,
                          offset: const Offset(0, 12),
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Icon(Icons.auto_awesome, size: 40, color: Color(0xFFF59E0B)),
                        ),
                        const SizedBox(height: 12),
                        const Center(
                          child: Text(
                            'How did today feel?',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Section 1: Tactile Mood List Row
                        _buildSectionHeader('OVERALL MOOD', isDark),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 46,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: _moods.length,
                            itemBuilder: (context, index) {
                              final mood = _moods[index];
                              final isSelected = _selectedMood == mood;
                              return _buildKineticPill(
                                label: mood,
                                isSelected: isSelected,
                                isDark: isDark,
                                onTap: () => setState(() => _selectedMood = mood),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Section 2: Segmented Fluid Stress Layout Slider
                        _buildSectionHeader('STRESS LEVEL', isDark),
                        const SizedBox(height: 8),
                        _buildSegmentedLevelSlider(isDark),
                        const SizedBox(height: 24),

                        // Section 3: Smooth, Premium Text Field Canvas
                        _buildSectionHeader('REFLECTIVE LOG', isDark),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _noteController,
                          maxLines: 4,
                          cursorColor: const Color(0xFFF59E0B),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                          decoration: InputDecoration(
                            hintText: 'What’s truly occupying your thoughts right now?',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white30 : Colors.black.withOpacity(0.3), 
                              fontSize: 14
                            ),
                            filled: true,
                            fillColor: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
                            contentPadding: const EdgeInsets.all(16),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03)
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: const Color(0xFFF59E0B).withOpacity(0.4)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Master Submission Action Button
                        _buildMasterSubmitButton(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Section Label Layout
  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: isDark ? Colors.white38 : Colors.black45,
      ),
    );
  }

  // Custom Kinetic Horizontal Selector Module
  Widget _buildKineticPill({
    required String label,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return StatefulBuilder(
      builder: (context, setPillState) {
        bool isPressed = false;
        return GestureDetector(
          onTapDown: (_) {
            HapticFeedback.selectionClick();
            setPillState(() => isPressed = true);
          },
          onTapUp: (_) => setPillState(() => isPressed = false),
          onTapCancel: () => setPillState(() => isPressed = false),
          onTap: onTap,
          child: AnimatedScale(
            scale: isPressed ? 0.94 : 1.0,
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08))
                    : (isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02)),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFF59E0B).withOpacity(0.4)
                      : (isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.01)),
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected 
                        ? (isDark ? Colors.white : Colors.black) 
                        : (isDark ? Colors.white54 : Colors.black54),
                  ),
                ),
              ),
            ),
          ),
        );
      }
    );
  }

  // Segmented Canvas Slider Custom Construction
  Widget _buildSegmentedLevelSlider(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.01)
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / _levels.length;
          final activeIndex = _levels.indexOf(_selectedLevel);

          return Stack(
            children: [
              // Sliding Back Canvas Pill
              AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                left: activeIndex * width,
                width: width,
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF222834) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                ),
              ),
              // Option Targets
              Row(
                children: List.generate(_levels.length, (index) {
                  final level = _levels[index];
                  final isSelected = _selectedLevel == level;

                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        setState(() => _selectedLevel = level);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: Text(
                            level,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected
                                  ? (isDark ? Colors.white : Colors.black87)
                                  : (isDark ? Colors.white38 : Colors.black38),
                            ),
                          ),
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
    );
  }

  // Premium Elastic Action Button
  Widget _buildMasterSubmitButton() {
    return StatefulBuilder(
      builder: (context, setBtnState) {
        bool isPressed = false;
        return GestureDetector(
          onTapDown: (_) {
            HapticFeedback.mediumImpact();
            setBtnState(() => isPressed = true);
          },
          onTapUp: (_) => setBtnState(() => isPressed = false),
          onTapCancel: () => setBtnState(() => isPressed = false),
          onTap: _saveReflection,
          child: AnimatedScale(
            scale: isPressed ? 0.96 : 1.0,
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOutCubic,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withOpacity(0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: const Text(
                'Commit Entry & Share Matrix',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white, 
                  fontSize: 15, 
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2
                ),
              ),
            ),
          ),
        );
      }
    );
  }
}