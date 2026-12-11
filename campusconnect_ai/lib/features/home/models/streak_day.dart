class StreakDay {
  final DateTime date;
  final String dayLetter;
  final String dayShortName;
  final int dayOfMonth;
  final bool isDone;
  final bool isToday;
  final bool isFuture;

  const StreakDay({
    required this.date,
    required this.dayLetter,
    required this.dayShortName,
    required this.dayOfMonth,
    required this.isDone,
    required this.isToday,
    required this.isFuture,
  });

  StreakDay copyWith({
    DateTime? date,
    String? dayLetter,
    String? dayShortName,
    int? dayOfMonth,
    bool? isDone,
    bool? isToday,
    bool? isFuture,
  }) {
    return StreakDay(
      date: date ?? this.date,
      dayLetter: dayLetter ?? this.dayLetter,
      dayShortName: dayShortName ?? this.dayShortName,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      isDone: isDone ?? this.isDone,
      isToday: isToday ?? this.isToday,
      isFuture: isFuture ?? this.isFuture,
    );
  }
}
