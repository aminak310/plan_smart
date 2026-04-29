import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/task_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;

  List<Map> allTasks = [];
  List<Map> filteredTasks = [];

  String currentFilter = "All";

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  Future<void> fetchTasks() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final response = await supabase
        .from('tasks')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    allTasks =
        (response as List<dynamic>).map((e) => e as Map).toList();

    applyFilter();
  }

  void applyFilter() {
    if (currentFilter == "Completed") {
      filteredTasks =
          allTasks.where((t) => t['is_completed'] == true).toList();
    } else if (currentFilter == "Pending") {
      filteredTasks =
          allTasks.where((t) => t['is_completed'] != true).toList();
    } else {
      filteredTasks = allTasks;
    }

    setState(() {});
  }

  void changeFilter(String filter) {
    currentFilter = filter;
    applyFilter();
  }

  Future<void> deleteTask(String id) async {
    await supabase.from('tasks').delete().eq('id', id);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Task deleted")),
    );

    fetchTasks();
  }

  Widget filterButton(String text) {
    final isSelected = currentFilter == text;

    return Expanded(
      child: GestureDetector(
        onTap: () => changeFilter(text),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blueAccent : Colors.grey[300],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("PlanSmart"),
        backgroundColor: Colors.blueAccent,

        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/calendar');
            },
          ),
          IconButton(
            icon: const Icon(Icons.show_chart, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/progress');
            },
          ),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                filterButton("All"),
                filterButton("Completed"),
                filterButton("Pending"),
              ],
            ),
            const SizedBox(height: 12),

            Expanded(
              child: filteredTasks.isEmpty
                  ? const Center(child: Text("No tasks found"))
                  : ListView.builder(
                itemCount: filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = filteredTasks[index];

                  return Dismissible(
                    key: Key(task['id']),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      color: Colors.red,
                      child: const Icon(Icons.delete,
                          color: Colors.white),
                    ),
                    onDismissed: (_) {
                      deleteTask(task['id']);
                    },
                    child: TaskCard(
                      task: task,
                      onUpdate: fetchTasks,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () {
          Navigator.pushNamed(context, '/add-task')
              .then((_) => fetchTasks());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}