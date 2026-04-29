import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/helpers.dart'; // Must import helpers for getPriorityColor & formatDate

class TaskCard extends StatefulWidget {
  final Map task;
  final VoidCallback? onUpdate;

  const TaskCard({super.key, required this.task, this.onUpdate});

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  final supabase = Supabase.instance.client;

  bool isCompleted = false;

  @override
  void initState() {
    super.initState();
    isCompleted = widget.task['is_completed'] ?? false;
  }

  Future<void> toggleComplete(bool? value) async {
    if (value == null) return;

    setState(() {
      isCompleted = value;
    });

    await supabase
        .from('tasks')
        .update({'is_completed': isCompleted})
        .eq('id', widget.task['id']);

    if (widget.onUpdate != null) widget.onUpdate!();
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = getPriorityColor(widget.task['priority'] ?? 'Medium');
    final dueDate = widget.task['due_date'] != null
        ? DateTime.tryParse(widget.task['due_date'])
        : null;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Checkbox(
              value: isCompleted,
              onChanged: toggleComplete,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.task['title'] ?? 'Untitled Task',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: priorityColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.task['priority'] ?? 'Medium',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (dueDate != null)
                        Text(
                          "Due: ${formatDate(dueDate)}",
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}