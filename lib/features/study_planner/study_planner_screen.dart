import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../models/study_session.dart';
import '../../services/local_storage_service.dart';

class StudyPlannerScreen extends StatefulWidget {
  final String? sessionId;

  const StudyPlannerScreen({super.key, this.sessionId});

  @override
  State<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  late int _goalSeconds;
  late int _remainingSeconds;
  Timer? _timer;
  StudySession? _session;

  @override
  void initState() {
    super.initState();
    final storage = LocalStorageService.instance;
    if (widget.sessionId != null) {
      for (final s in storage.studySessions) {
        if (s.id == widget.sessionId) {
          _session = s;
          break;
        }
      }
    }
    if (_session != null) {
      _goalSeconds = _session!.targetMinutes * 60;
      _remainingSeconds = _goalSeconds;
    } else {
      _goalSeconds = 25 * 60;
      _remainingSeconds = _goalSeconds;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_timer != null && _timer!.isActive) return;
    HapticFeedback.selectionClick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 0) {
        _timer?.cancel();
        return;
      }
      setState(() {
        _remainingSeconds--;
      });
    });
  }

  void _pauseTimer() {
    HapticFeedback.selectionClick();
    _timer?.cancel();
    setState(() {});
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final elapsedSeconds = _goalSeconds - _remainingSeconds;
    final progress = (elapsedSeconds / _goalSeconds).clamp(0.0, 1.0);
    final percentText = '${(progress * 100).round()}%';

    final courseNames = <String, String>{
      'MATH 204': 'MATH 204 • Linear Algebra',
      'CS 202': 'CS 202 • Data Structures',
      'CS 301': 'CS 301 • Operating Systems',
      'CS 240': 'CS 240 • Database Systems',
    };
    final courseTitle = _session != null
        ? (courseNames[_session!.courseCode] ??
              '${_session!.courseCode} • Study Session')
        : 'Pomodoro Timer';
    final topic = _session != null ? _session!.topic : 'Deep Study Session';
    final goalMinutes = _goalSeconds ~/ 60;

    return Scaffold(
      backgroundColor: isDark ? context.bgColor : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? context.bgColor : Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: CircularIconButton(
              icon: Icons.arrow_back_rounded,
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.accentPurple.withValues(alpha: 0.22)
                : const Color(0xFFF5E8FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Focus Mode',
            style: TextStyle(
              color: isDark ? const Color(0xFFD8B4FE) : const Color(0xFF6D28D9),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          courseTitle,
                          style: TextStyle(
                            color: context.primaryColor,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          topic,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 224,
                              height: 224,
                              child: CircularProgressIndicator(
                                value: 1.0,
                                strokeWidth: 10,
                                backgroundColor: isDark
                                    ? AppColors.primaryLight.withValues(
                                        alpha: 0.2,
                                      )
                                    : AppColors.primarySoft,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isDark
                                      ? AppColors.primaryLight.withValues(
                                          alpha: 0.25,
                                        )
                                      : AppColors.primarySoft,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _formatDuration(_remainingSeconds),
                                  style: TextStyle(
                                    fontSize: 38,
                                    fontWeight: FontWeight.bold,
                                    color: context.textPrimary,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'of $goalMinutes:00 goal',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: context.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Session Progress',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: context.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              percentText,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: context.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: context.dividerColor,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              context.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _pauseTimer,
                        icon: Icon(
                          Icons.pause_rounded,
                          color: context.textPrimary,
                          size: 18,
                        ),
                        label: Text(
                          'Pause',
                          style: TextStyle(
                            color: context.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 15.5,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: context.surfaceColor,
                          side: BorderSide(color: context.borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _startTimer,
                        icon: const Icon(
                          Icons.play_arrow_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                        label: const Text(
                          'Resume',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    _timer?.cancel();
                    HapticFeedback.mediumImpact();
                    if (_session != null) {
                      await LocalStorageService.instance.completeStudySession(
                        _session!.id,
                      );
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.stop_circle_outlined,
                    color: isDark
                        ? const Color(0xFFFCA5A5)
                        : AppColors.dangerDark,
                    size: 18,
                  ),
                  label: Text(
                    'End Session',
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFFCA5A5)
                          : AppColors.dangerDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 15.5,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? AppColors.danger.withValues(alpha: 0.2)
                        : AppColors.dangerSurface,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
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
}
