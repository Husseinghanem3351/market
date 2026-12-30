class SystemLogEntity {
  const SystemLogEntity({
    this.id,
    required this.operation,
    required this.details,
    required this.userName,
    required this.dateAndTime,
  });

  final int? id;
  final String operation;
  final String details;
  final String userName;
  final String dateAndTime;
}
