class CourseClass {
  final int index;
  final String dateTimeIso;

  CourseClass({required this.index, required this.dateTimeIso});

  DateTime get dateTime => DateTime.parse(dateTimeIso);

  factory CourseClass.fromEntry(int idx, dynamic value) {
    return CourseClass(
      index: idx,
      dateTimeIso: value is String ? value : value.toString(),
    );
  }

  String toValue() => dateTimeIso;
}