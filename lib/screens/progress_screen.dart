import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ─── AppTheme (shared — import from theme.dart if you have it) ────────────────
class AppTheme {
  static const Color bg         = Color(0xFF0E0F17);
  static const Color surface    = Color(0xFF1C1E2A);
  static const Color surfaceAlt = Color(0xFF13141F);
  static const Color border     = Color(0xFF2A2D3D);
  static const Color accent     = Color(0xFF6C63FF);
  static const Color accentSoft = Color(0xFFA78BFA);
  static const Color textPri    = Color(0xFFE5E7EB);
  static const Color textSec    = Color(0xFF6B7280);
  static const Color textMuted  = Color(0xFF4B5563);
  static const Color success    = Color(0xFF10B981);
  static const Color warning    = Color(0xFFF59E0B);
  static const Color danger     = Color(0xFFEF4444);
}

// ─── Arc painter for the ring chart ──────────────────────────────────────────
class _RingPainter extends CustomPainter {
  final double progress; // 0.0 – 1.0
  _RingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = (size.width - 20) / 2;
    const strokeW = 12.0;

    // Track
    final trackPaint = Paint()
      ..color = AppTheme.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(Offset(cx, cy), radius, trackPaint);

    // Progress arc
    if (progress > 0) {
      final arcPaint = Paint()
        ..color = AppTheme.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: radius),
        -pi / 2,
        2 * pi * progress,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

// ─── Progress Screen ──────────────────────────────────────────────────────────
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;

  int totalTasks     = 0;
  int completedTasks = 0;
  bool isLoading     = true;

  late final AnimationController _ringCtrl;
  late final Animation<double>   _ringAnim;

  // ── Derived ──────────────────────────────────────────────────────────────────
  int    get pendingTasks    => totalTasks - completedTasks;
  double get completionRate  => totalTasks == 0 ? 0 : completedTasks / totalTasks;
  int    get completionPct   => (completionRate * 100).round();

  String get motivationLabel {
    if (completionPct >= 100) return 'All done! 🎉';
    if (completionPct >= 75)  return 'Almost there!';
    if (completionPct >= 50)  return 'Halfway through';
    if (completionPct >= 25)  return 'Keep it up!';
    return 'Let\'s get started';
  }

  @override
  void initState() {
    super.initState();
    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _ringAnim = CurvedAnimation(parent: _ringCtrl, curve: Curves.easeOutCubic);
    fetchProgress();
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    super.dispose();
  }

  // ── Data ─────────────────────────────────────────────────────────────────────
  Future<void> fetchProgress() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    if (mounted) setState(() => isLoading = true);

    final response = await supabase
        .from('tasks')
        .select()
        .eq('user_id', user.id);

    if (!mounted) return;

    final List tasks = response as List? ?? [];
    final int completed =
        tasks.where((t) => t['is_completed'] == true).length;

    setState(() {
      totalTasks     = tasks.length;
      completedTasks = completed;
      isLoading      = false;
    });

    // Animate ring to new value
    _ringCtrl.animateTo(completionRate);
  }

  // ── Build ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.accent,
                  strokeWidth: 2,
                ),
              )
                  : _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      color: AppTheme.bg,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border, width: 0.5),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppTheme.textSec,
                size: 15,
              ),
            ),
          ),
          const SizedBox(width: 14),
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: Colors.white,
              ),
              children: [
                TextSpan(text: 'My '),
                TextSpan(
                  text: 'Progress',
                  style: TextStyle(color: AppTheme.accent),
                ),
              ],
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: fetchProgress,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border, width: 0.5),
              ),
              child: const Icon(
                Icons.refresh_rounded,
                color: AppTheme.textSec,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────────────
  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        children: [
          _buildRingCard(),
          const SizedBox(height: 16),
          _buildStatRow(),
          const SizedBox(height: 16),
          _buildProgressBarCard(),
          const SizedBox(height: 16),
          _buildBreakdownCard(),
        ],
      ),
    );
  }

  // ── Ring card ─────────────────────────────────────────────────────────────────
  Widget _buildRingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 140,
            height: 140,
            child: AnimatedBuilder(
              animation: _ringAnim,
              builder: (context, _) {
                return CustomPaint(
                  painter: _RingPainter(_ringAnim.value * completionRate / completionRate.clamp(0.001, 1)),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$completionPct%',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -1,
                          ),
                        ),
                        const Text(
                          'done',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSec,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Text(
            motivationLabel,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$completedTasks of $totalTasks tasks completed',
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSec,
            ),
          ),
        ],
      ),
    );
  }

  // ── Stat row ──────────────────────────────────────────────────────────────────
  Widget _buildStatRow() {
    return Row(
      children: [
        _statCard(
          label: 'Total',
          value: '$totalTasks',
          icon: Icons.task_alt_rounded,
          iconColor: AppTheme.accentSoft,
          iconBg: AppTheme.accent.withOpacity(0.12),
        ),
        const SizedBox(width: 12),
        _statCard(
          label: 'Done',
          value: '$completedTasks',
          icon: Icons.check_circle_outline_rounded,
          iconColor: AppTheme.success,
          iconBg: AppTheme.success.withOpacity(0.12),
        ),
        const SizedBox(width: 12),
        _statCard(
          label: 'Pending',
          value: '$pendingTasks',
          icon: Icons.radio_button_unchecked_rounded,
          iconColor: AppTheme.warning,
          iconBg: AppTheme.warning.withOpacity(0.12),
        ),
      ],
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: iconColor, size: 16),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.5,
                height: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSec,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Progress bar card ─────────────────────────────────────────────────────────
  Widget _buildProgressBarCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Completion rate',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPri,
                ),
              ),
              Text(
                '$completionPct%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accentSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: AnimatedBuilder(
              animation: _ringAnim,
              builder: (context, _) => LinearProgressIndicator(
                value: _ringAnim.value,
                minHeight: 8,
                backgroundColor: AppTheme.border,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Segment labels
          Row(
            children: [
              _segmentDot(AppTheme.accent, 'Completed'),
              const SizedBox(width: 16),
              _segmentDot(AppTheme.border, 'Remaining'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _segmentDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textSec,
          ),
        ),
      ],
    );
  }

  // ── Breakdown card ────────────────────────────────────────────────────────────
  Widget _buildBreakdownCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BREAKDOWN',
            style: TextStyle(
              fontSize: 10,
              color: AppTheme.textMuted,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          _breakdownRow(
            label: 'Completed',
            count: completedTasks,
            total: totalTasks,
            color: AppTheme.success,
          ),
          const SizedBox(height: 12),
          _breakdownRow(
            label: 'Pending',
            count: pendingTasks,
            total: totalTasks,
            color: AppTheme.warning,
          ),
        ],
      ),
    );
  }

  Widget _breakdownRow({
    required String label,
    required int count,
    required int total,
    required Color color,
  }) {
    final pct = total == 0 ? 0.0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textPri,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$count tasks · ${(pct * 100).round()}%',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSec,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 5,
            backgroundColor: AppTheme.border,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}