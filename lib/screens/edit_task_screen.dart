import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditTaskScreen extends StatefulWidget {
  final Map task;

  const EditTaskScreen({super.key, required this.task});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final supabase = Supabase.instance.client;

  final TextEditingController titleController = TextEditingController();
  String priority = "Medium";
  DateTime? selectedDate;
  bool isCompleted = false; // optional

  @override
  void initState() {
    super.initState();

    // Load existing task data
    titleController.text = widget.task['title'] ?? '';
    priority = widget.task['priority'] ?? 'Medium';

    // Only parse due_date if it exists
    if (widget.task['due_date'] != null) {
      selectedDate = DateTime.tryParse(widget.task['due_date']);
    }

    // Optional: load completed status
    if (widget.task['is_completed'] != null) {
      isCompleted = widget.task['is_completed'] as bool;
    }
  }

  Future<void> updateTask() async {
    await supabase.from('tasks').update({
      'title': titleController.text,
      'priority': priority,
      'due_date': selectedDate?.toIso8601String(),
      'is_completed': isCompleted,
    }).eq('id', widget.task['id']);

    if (mounted) {
      Navigator.pop(context); // Return to HomeScreen
    }
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Task")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Task Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: priority,
              items: const [
                DropdownMenuItem(value: "High", child: Text("High")),
                DropdownMenuItem(value: "Medium", child: Text("Medium")),
                DropdownMenuItem(value: "Low", child: Text("Low")),
              ],
              onChanged: (value) {
                setState(() {
                  priority = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Priority",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    selectedDate == null
                        ? "No Date Selected"
                        : "Date: ${selectedDate!.toLocal().toString().split(' ')[0]}",
                  ),
                ),
                ElevatedButton(
                  onPressed: pickDate,
                  child: const Text("Pick Date"),
                )
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: isCompleted,
                  onChanged: (val) {
                    setState(() {
                      isCompleted = val ?? false;
                    });
                  },
                ),
                const Text("Mark as Completed")
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: updateTask,
                child: const Text("Update Task"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}