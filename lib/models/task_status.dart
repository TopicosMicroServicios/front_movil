import 'task_result.dart';

class TaskStatus {
  final String taskId;
  final String status;
  final int? current;
  final int? total;
  final Map<String, dynamic>? meta;
  final TaskResult? result;

  TaskStatus({
    required this.taskId,
    required this.status,
    this.current,
    this.total,
    this.meta,
    this.result,
  });

  factory TaskStatus.fromJson(Map<String, dynamic> json) {
    return TaskStatus(
      taskId: json['task_id'] ?? '',
      status: json['status'] ?? '',
      current: json['current'] ?? 0,
      total: json['total'] ?? 0,
      meta: json['meta'] ?? {},
      result: json['result'] != null ? TaskResult.fromJson(json['result']) : null,
    );
  }

  bool get isSuccess => status == 'SUCCESS';
  bool get isFailure => status == 'FAILURE';
  bool get isPending => status == 'PENDING';
  bool get isRevoked => status == 'REVOKED';

  String? get errorMessage {
    if (meta != null && meta!.containsKey('error_message')) {
      return meta!['error_message'];
    }
    return null;
  }

  String? get errorType {
    if (meta != null && meta!.containsKey('error_type')) {
      return meta!['error_type'];
    }
    return null;
  }
}