import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task_manager_ui/data/task.dart';
import 'package:task_manager_ui/model/task.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskListApp(),
    ),
  );
}

class TaskListApp extends StatefulWidget {
  const TaskListApp({super.key});
  @override
  State<TaskListApp> createState() => _TaskListAppState();
}

class _TaskListAppState extends State<TaskListApp> {
  void _startTask(int index) {
    setState(() {
      tasks[index].status = "Started";
    });
  }

  void _completeTask(int index) {
    setState(() {
      tasks[index].status = "Completed";
      tasks[index].completionDate = DateTime.now();
    });
  }

  void _editDate(int index) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: tasks[index].startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        tasks[index].startDate = picked;
      });
    }
  }

  String _getDueLabel(Task task) {
  final now = DateTime.now();

  if (task.status == "Completed") {
    final date = task.completionDate ?? task.startDate;
    return "Completed: ${DateFormat('MMM d').format(date)}";
  }

  if (task.startDate.isBefore(now) && task.status != "Completed") {
    final diff = now.difference(task.startDate);

    if (diff.inHours >= 24) {
      return "Overdue – ${diff.inDays} day${diff.inDays > 1 ? 's' : ''}";
    } else {
      return "Overdue – ${diff.inHours}h ${diff.inMinutes % 60}m";
    }
  }

  final daysDiff = task.startDate.difference(now).inDays;
  if (daysDiff == 0) return "Due Tomorrow";
  return "Due in $daysDiff day${daysDiff > 1 ? 's' : ''}";
}


  Color _getDueColor(Task task) {
    if (task.status == "Completed") return Colors.green;
    if (task.startDate.isBefore(DateTime.now())) return Colors.red;
    return Colors.orange;
  }

  Color _getIdColor(Task task) {
    if (task.status == "Completed") return Colors.green;
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Tasks"), backgroundColor: Colors.white),
      body: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          Task task = tasks[index];
          return Opacity(
            opacity: task.status == "Completed" ? 0.5 : 1.0,
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 10,
                      height: 80,
                      color: _getIdColor(task),
                    ),
                    Expanded(
                      child: ListTile(
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              task.id,
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                                decorationColor: Colors.blue,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              children: [
                                Text(
                                  _getDueLabel(task),
                                  style: TextStyle(
                                    color: _getDueColor(task),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (task.status != "Completed") ...[
                                  const SizedBox(width: 5),
                                  InkWell(
                                    onTap: () => _editDate(index),
                                    child: const Icon(
                                      Icons.edit_square,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(task.description),
                                InkWell(
                                  onTap: (task.status == "Not Started")
                                      ? () => _editDate(index)
                                      : null,
                                  child: Row(
                                    children: [
                                      Text(
                                        task.status == "Not Started"
                                            ? "Start: ${DateFormat('MMM d').format(task.startDate)}"
                                            : "Started: ${DateFormat('MMM d').format(task.startDate)}",
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      if (task.status == "Not Started")
                                        const Padding(
                                          padding: EdgeInsets.only(left: 4),
                                          child: Icon(
                                            Icons.edit_square,
                                            size: 16,
                                            color: Colors.grey,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: task.assignedTo,
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const WidgetSpan(
                                          child: SizedBox(width: 10)),
                                      if (task.highPriority)
                                        const TextSpan(
                                          text: "High Priority ",
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (task.status == "Not Started")
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 0),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () => _startTask(index),
                                    child: const Text(
                                      "Start Task",
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                if (task.status == "Started")
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 0),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () => _completeTask(index),
                                    child: Row(
                                      children: const [
                                        Icon(
                                          Icons.check,
                                          color: Colors.green,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          "Mark as complete",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Divider(color: Colors.grey.shade300, height: 1),
              ],
            ),
          );
        },
      ),
    );
  }
}
