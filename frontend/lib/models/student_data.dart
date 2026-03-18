class ScheduleItem {
  final int id;
  final String subject;
  final String room;
  final int weekday;
  final String startTime;
  final String endTime;

  ScheduleItem({
    required this.id,
    required this.subject,
    required this.room,
    required this.weekday,
    required this.startTime,
    required this.endTime,
  });

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      id: json['id'],
      subject: json['subject'],
      room: json['room'],
      weekday: json['weekday'],
      startTime: json['start_time'],
      endTime: json['end_time'],
    );
  }
}

class MoodLog {
  final int id;
  final int level;
  final String? note;
  final DateTime date;

  MoodLog({
    required this.id,
    required this.level,
    this.note,
    required this.date,
  });

  factory MoodLog.fromJson(Map<String, dynamic> json) {
    return MoodLog(
      id: json['id'],
      level: json['level'],
      note: json['note'],
      date: DateTime.parse(json['date']),
    );
  }
}
