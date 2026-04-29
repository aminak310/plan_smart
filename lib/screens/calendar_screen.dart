import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import '../widgets/task_card.dart';

// ─── AppTheme (move to shared theme.dart if not already done) ─────────────────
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

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final supabase = Supabase.instance.client;

  DateTime selectedDay = DateTime.now();
  DateTime focusedDay  = DateTime.now();

  List<Map<String, dynamic>> allTasks      = [];
  List<Map<String, dynamic>> selectedTasks = [];

  bool isLoading = true;

  // ── Derived: which days have tasks (for dot markers) ─────────────────────────
  Set<String> get taskDays => allTasks
      .where((t) => t['due_date'] != null)
      .map((t) => _dayKey(DateTime.parse(t['due_date'] as String)))
      .toSet();

  String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  bool _hasTasksOnDay(DateTime day) => taskDays.contains(_dayKey(day));

  // ── Counts for selected day ───────────────────────────────────────────────────
  int get doneCount    => selectedTasks.where((t) => t['is_completed'] == true).length;
  int get pendingCount => selectedTasks.where((t) => t['is_completed'] != true).length;

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  // ── Data ─────────────────────────────────────────────────────────────────────
  Future<void> fetchTasks() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    if (mounted) setState(() => isLoading = true);

    final response = await supabase
        .from('tasks')
        .select()
        .eq('user_id', user.id);

    if (!mounted) return;

    allTasks = (response as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    setState(() => isLoading = false);
    filterTasksByDate(selectedDay);
  }

  void filterTasksByDate(DateTime date) {
    setState(() {
      selectedTasks = allTasks.where((task) {
        if (task['due_date'] == null) return false;
        final taskDate = DateTime.parse(task['due_date'] as String);
        return taskDate.year == date.year &&
            taskDate.month == date.month &&
            taskDate.day == date.day;
      }).toList();
    });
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
            _buildCalendar(),
            _buildDayBadges(),
            _buildSectionLabel(),
            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.accent,
                  strokeWidth: 2,
                ),
              )
                  : _buildTaskList(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────────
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
                TextSpan(text: 'Task '),
                TextSpan(
                  text: 'Calendar',
                  style: TextStyle(color: AppTheme.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Calendar ─────────────────────────────────────────────────────────────────
  Widget _buildCalendar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: TableCalendar(
        focusedDay: focusedDay,
        firstDay: DateTime(2024),
        lastDay: DateTime(2030),
        selectedDayPredicate: (day) => isSameDay(selectedDay, day),
        onDaySelected: (selected, focused) {
          setState(() {
            selectedDay = selected;
            focusedDay  = focused;
          });
          filterTasksByDate(selected);
        },
        calendarBuilders: CalendarBuilders(
          markerBuilder: (context, day, events) {
            if (_hasTasksOnDay(day)) {
              return Positioned(
                bottom: 4,
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: AppTheme.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }
            return null;
          },
        ),
        calendarStyle: CalendarStyle(
          selectedDecoration: const BoxDecoration(
            color: AppTheme.accent,
            shape: BoxShape.circle,
          ),
          selectedTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          todayDecoration: BoxDecoration(
            color: AppTheme.accent.withOpacity(0.20),
            shape: BoxShape.circle,
          ),
          todayTextStyle: const TextStyle(
            color: AppTheme.accentSoft,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          defaultTextStyle: const TextStyle(
            color: AppTheme.textPri,
            fontSize: 14,
          ),
          weekendTextStyle: const TextStyle(
            color: AppTheme.textSec,
            fontSize: 14,
          ),
          outsideTextStyle: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 14,
          ),
          cellMargin: const EdgeInsets.all(4),
          markersMaxCount: 1,
        ),
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          leftChevronIcon: Icon(
            Icons.chevron_left_rounded,
            color: AppTheme.textSec,
            size: 22,
          ),
          rightChevronIcon: Icon(
            Icons.chevron_right_rounded,
            color: AppTheme.textSec,
            size: 22,
          ),
          headerPadding: EdgeInsets.symmetric(vertical: 10),
        ),
        daysOfWeekStyle: const DaysOfWeekStyle(
          weekdayStyle: TextStyle(
            color: AppTheme.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          weekendStyle: TextStyle(
            color: AppTheme.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ── Day summary badges ────────────────────────────────────────────────────────
  Widget _buildDayBadges() {
    final label = isSameDay(selectedDay, DateTime.now())
        ? 'Today'
        : _formatShortDate(selectedDay);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          if (selectedTasks.isNotEmpty) ...[
            _miniChip(label: '$doneCount done',       color: AppTheme.success),
            const SizedBox(width: 6),
            _miniChip(label: '$pendingCount pending', color: AppTheme.warning),
          ],
        ],
      ),
    );
  }

  Widget _miniChip({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.30), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  // ── Section label ─────────────────────────────────────────────────────────────
  Widget _buildSectionLabel() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'TASKS',
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.textMuted,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ── Task list ────────────────────────────────────────────────────────────────
  Widget _buildTaskList() {
    if (selectedTasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border, width: 0.5),
              ),
              child: const Icon(
                Icons.event_available_rounded,
                color: AppTheme.textMuted,
                size: 26,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No tasks for this day',
              style: TextStyle(color: AppTheme.textSec, fontSize: 14),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap a date to see its tasks',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: selectedTasks.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TaskCard(
            task: selectedTasks[index],
            onUpdate: fetchTasks,
          ),
        );
      },
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────────
  String _formatShortDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}