import 'group_task.dart';

class InscripcionAsyncResponse {
  final String mainTaskId;
  final List<GroupTask> groupTasks;
  final String status;
  final String message;

  InscripcionAsyncResponse({
    required this.mainTaskId,
    required this.groupTasks,
    required this.status,
    required this.message,
  });

  factory InscripcionAsyncResponse.fromJson(Map<String, dynamic> json) {
    return InscripcionAsyncResponse(
      mainTaskId: json['main_task_id'],
      groupTasks: (json['group_tasks'] as List)
          .map((task) => GroupTask.fromJson(task))
          .toList(),
      status: json['status'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'main_task_id': mainTaskId,
      'group_tasks': groupTasks.map((task) => task.toJson()).toList(),
      'status': status,
      'message': message,
    };
  }
}