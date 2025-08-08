class Task {
  String id;
  String description;
  String assignedTo;
  DateTime startDate;
  String status;
  bool highPriority;
  DateTime? completionDate;

  Task({
    required this.id,
    required this.description,
    required this.assignedTo,
    required this.startDate,
    required this.status,
    this.highPriority = false,
    required this.completionDate,
  });
}