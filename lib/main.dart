import 'package:flutter/material.dart';

void main() {
  runApp(const TaskApp());
}

class TaskApp extends StatelessWidget {
  const TaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskPage(),
    );
  }
}

class Task {
  String title;
  bool isDone;

  Task(this.title, {this.isDone = false});
}

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  List<Task> tasks = [
    Task("Complete Flutter assignment"),
    Task("Review Clean Architecture", isDone: true),
    Task("Practice widget catalog"),
  ];

  Task? recentlyDeletedTask;
  int? recentlyDeletedTaskIndex;

  Future<bool> _confirmDelete(BuildContext context, String task) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Confirm Delete"),
            content: Text("Are you sure you want to delete \"$task\"?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text("Delete"),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _deleteTask(int index) {
    setState(() {
      recentlyDeletedTask = tasks[index];
      recentlyDeletedTaskIndex = index;
      tasks.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Deleted: ${recentlyDeletedTask!.title}"),
        action: SnackBarAction(
          label: "Undo",
          onPressed: () {
            setState(() {
              tasks.insert(recentlyDeletedTaskIndex!, recentlyDeletedTask!);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task Manager"), centerTitle: true),
      body: ReorderableListView(
        padding: const EdgeInsets.symmetric(vertical: 10),
        children: [
          for (int index = 0; index < tasks.length; index++)
            Dismissible(
              key: ValueKey(tasks[index].title),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) =>
                  _confirmDelete(context, tasks[index].title),
              onDismissed: (_) => _deleteTask(index),
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              child: Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.drag_handle),
                  title: Text(
                    tasks[index].title,
                    style: TextStyle(
                      decoration: tasks[index].isDone
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  trailing: Checkbox(
                    value: tasks[index].isDone,
                    onChanged: (value) {
                      setState(() {
                        tasks[index].isDone = value ?? false;
                      });
                    },
                  ),
                ),
              ),
            ),
        ],
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (newIndex > oldIndex) newIndex--;
            final task = tasks.removeAt(oldIndex);
            tasks.insert(newIndex, task);
          });
        },
      ),
    );
  }
}
