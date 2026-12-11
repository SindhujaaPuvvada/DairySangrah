class Task {
  final String taskId;
  final String farmId;
  final String taskType;
  final String? taskFrequency;
  final String? taskRelatedTo;
  final String taskTitle;
  final String taskDetails;
  final DateTime? taskShowDate;
  DateTime? taskClosedDate;
  final DateTime createdAt;

  Task({
    required this.taskId,
    required this.farmId,
    required this.taskType,
    this.taskFrequency,
    this.taskRelatedTo,
    required this.taskTitle,
    required this.taskDetails,
    required this.taskShowDate,
    this.taskClosedDate,
    required this.createdAt,
  });

  factory Task.fromDB(Map<String, dynamic> data) {
    return Task(
      taskId: data['taskId'].toString(),
      farmId: data['farmId'].toString(),
      taskType: data['taskType'],
      taskFrequency: data['taskFrequency'],
      taskRelatedTo: data['taskRelatedTo'],
      taskTitle: data['taskTitle'],
      taskDetails: data['taskDetails'],
      taskShowDate: (data['taskShowDate'] != null)
          ? DateTime.parse(data['taskShowDate'])
          : null,
      taskClosedDate: (data['taskClosedDate'] != null)
          ? DateTime.parse(data['taskClosedDate'])
          : null,
      createdAt: DateTime.parse(data['createdAt']),
    );
  }

  Map<String, dynamic> toDB() {
    return {
      'farmId': farmId,
      'taskType': taskType,
      'taskFrequency': taskFrequency,
      'taskRelatedTo': taskRelatedTo,
      'taskTitle': taskTitle,
      'taskDetails': taskDetails,
      'taskShowDate': (taskShowDate != null)
          ? taskClosedDate!.toIso8601String().split('.')[0]
          : null,
      'taskClosedDate': (taskClosedDate != null)
          ? taskClosedDate!.toIso8601String().split('.')[0]
          : null,
      'createdAt': createdAt.toIso8601String().split('.')[0],
    };
  }
}
