import '../../../../models/session.dart';

List<DateTime> defaultSessionDates = [
  DateTime(2026, 4, 5, 12, 0),
  DateTime(2026, 4, 7, 12, 0),
  DateTime(2026, 4, 8, 12, 0),
  DateTime(2026, 4, 10, 12, 0),
  DateTime(2026, 4, 12, 12, 0),
  DateTime(2026, 4, 14, 12, 0),
  DateTime(2026, 4, 16, 12, 0),
  DateTime(2026, 4, 18, 12, 0),
  DateTime(2026, 4, 20, 12, 0),
  DateTime(2026, 4, 22, 12, 0),
];

final List<Session> defaultSessions = List.generate(
  defaultSessionDates.length,
  (index) {
    return Session(
      startTime: defaultSessionDates[index],
      endTime: defaultSessionDates[index].add(Duration(hours: 1)),
      id: '${DateTime.now().millisecondsSinceEpoch}_$index',
      status: SessionStatus.offline,
      code: 'N/A',
      attendance: [],
      recordMethod: RecordMethod.auto,
    );
  },
);
