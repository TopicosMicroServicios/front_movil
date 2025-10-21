class GroupTask {
  final String grupo;
  final String taskId;

  GroupTask({
    required this.grupo,
    required this.taskId,
  });

  factory GroupTask.fromJson(Map<String, dynamic> json) {
    return GroupTask(
      grupo: json['grupo'],
      taskId: json['task_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'grupo': grupo,
      'task_id': taskId,
    };
  }
}