class QueueArgs {
  final int queueId;
  final int queueNo;
  final String queueDate;

  final String customerName;
  final String phone;

  final int serviceId;
  final String serviceName;
  final int total;

  QueueArgs({
    required this.queueId,
    required this.queueNo,
    required this.queueDate,
    required this.customerName,
    required this.phone,
    required this.serviceId,
    required this.serviceName,
    required this.total,
  });
}
