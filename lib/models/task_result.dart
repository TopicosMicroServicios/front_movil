import 'task_result_data.dart';

class TaskResult {
  final String status;
  final String message;
  final String grupo;
  final String error;
  final TaskResultData? data;

  TaskResult({
    required this.status,
    required this.message,
    required this.grupo,
    required this.error,
    this.data,
  });

  factory TaskResult.fromJson(Map<String, dynamic> json) {
    return TaskResult(
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      grupo: json['grupo'] ?? '',
      error: json['error'] ?? '',
      data: json['data'] != null ? TaskResultData.fromJson(json['data']) : null,
    );
  }
}