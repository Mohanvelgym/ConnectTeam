class DailyReport {
  final int reportId;
  final int userId;
  final String dateAndTime;
  final String projectTitle;
  final String workItem;
  final String description;
  final String workedHrs;
  final String taskStatus;

  DailyReport({
    required this.reportId,
    required this.userId,
    required this.dateAndTime,
    required this.projectTitle,
    required this.workItem,
    required this.description,
    required this.workedHrs,
    required this.taskStatus,
  });

  factory DailyReport.fromJson(Map<String, dynamic> json) {
    return DailyReport(
      reportId: json['reportId'],
      userId: json['userId'],
      dateAndTime: json['dateAndTime'],
      projectTitle: json['projectTitle'],
      workItem: json['workItem'],
      description: json['description'],
      workedHrs: json['workedHrs'].toString(),
      taskStatus: json['taskStatus'],
    );
  }
}
