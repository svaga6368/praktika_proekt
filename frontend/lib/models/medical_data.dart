class MedicalDocument {
  final int id;
  final String type;
  final String status;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String? comment;

  MedicalDocument({
    required this.id,
    required this.type,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.comment,
  });

  factory MedicalDocument.fromJson(Map<String, dynamic> json) {
    return MedicalDocument(
      id: json['id'],
      type: json['type'],
      status: json['status'],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      reason: json['reason'],
      comment: json['comment'],
    );
  }
}
