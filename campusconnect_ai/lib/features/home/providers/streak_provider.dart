import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/streak_day.dart';

const String _kStreakDatesPrefKey = 'campusconnect_active_streak_dates';
const String _kStreakInitializedPrefKey = 'campusconnect_streak_initialized_v2';

class StreakState {
  final int streakCount;
  final Set<String> activeDates;
  final List<StreakDay> currentWeekDays;
  final bool isTodayDone;
  final int earnedXp;

  const StreakState({
    required this.streakCount,
    required this.activeDates,
    required this.currentWeekDays,
    required this.isTodayDone,
    required this.earnedXp,
  });

  StreakState copyWith({
    int? streakCount,
    Set<String>? activeDates,
    List<StreakDay>? currentWeekDays,
    bool? isTodayDone,
    int? earnedXp,
  }) {
    return StreakState(
      streakCount: streakCount ?? this.streakCount,
      activeDates: activeDates ?? this.activeDates,
      currentWeekDays: currentWeekDays ?? this.currentWeekDays,
      isTodayDone: isTodayDone ?? this.isTodayDone,
      earnedXp: earnedXp ?? this.earnedXp,
    );
  }
}

class StreakNotifier extends Notifier<StreakState> {
  static String formatDate(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static DateTime _normalize(DateTime d) {
    return DateTime(d.year, d.month, d.day);
  }

  @override
  StreakState build() {
    final now = DateTime.now();
    final today = _normalize(now);

    // Initial default: 12 consecutive active days ending with today
    // so the user starts with the 12-day streak baseline
    final initialDates = <String>{};
    for (int i = 0; i < 12; i++) {
      final d = today.subtract(Duration(days: i));
      initialDates.add(formatDate(d));
    }

    final initialWeek = _computeWeekDays(initialDates, today);
    final initialStreak = _computeStreak(initialDates, today);
    final initialTodayDone = initialDates.contains(formatDate(today));

    // Asynchronously sync with SharedPreferences
    _loadFromStorage(today, initialDates);

    return StreakState(
      streakCount: initialStreak,
      activeDates: initialDates,
      currentWeekDays: initialWeek,
      isTodayDone: initialTodayDone,
      earnedXp: initialStreak * 25,
    );
  }

  Future<void> _loadFromStorage(DateTime today, Set<String> defaultDates) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isInitialized = prefs.getBool(_kStreakInitializedPrefKey) ?? false;

      if (!isInitialized) {
        // First run: save the initial default seed
        await prefs.setStringList(_kStreakDatesPrefKey, defaultDates.toList());
        await prefs.setBool(_kStreakInitializedPrefKey, true);
        return;
      }

      final savedList = prefs.getStringList(_kStreakDatesPrefKey);
      if (savedList != null) {
        final activeSet = savedList.toSet();
        // Today is active if the user opened the app
        activeSet.add(formatDate(today));
        await prefs.setStringList(_kStreakDatesPrefKey, activeSet.toList());

        final weekDays = _computeWeekDays(activeSet, today);
        final streak = _computeStreak(activeSet, today);

        state = StreakState(
          streakCount: streak,
          activeDates: activeSet,
          currentWeekDays: weekDays,
          isTodayDone: activeSet.contains(formatDate(today)),
          earnedXp: streak * 25,
        );
      }
    } catch (_) {
      // Ignore storage errors in test / fallback mode
    }
  }

  /// Record activity for today (when user opens or works in the app)
  Future<void> recordTodayActivity() async {
    final today = _normalize(DateTime.now());
    final todayKey = formatDate(today);

    if (state.activeDates.contains(todayKey) && state.isTodayDone) {
      return;
    }

    final newDates = Set<String>.from(state.activeDates)..add(todayKey);
    final newWeek = _computeWeekDays(newDates, today);
    final newStreak = _computeStreak(newDates, today);

    state = StreakState(
      streakCount: newStreak,
      activeDates: newDates,
      currentWeekDays: newWeek,
      isTodayDone: true,
      earnedXp: newStreak * 25,
    );

    _persistDates(newDates);
  }

  /// Toggle a date's active status (useful for testing missed days vs worked days)
  Future<void> toggleDate(DateTime targetDate) async {
    final today = _normalize(DateTime.now());
    final normTarget = _normalize(targetDate);
    final targetKey = formatDate(normTarget);

    // Cannot toggle future dates
    if (normTarget.isAfter(today)) return;

    final newDates = Set<String>.from(state.activeDates);
    if (newDates.contains(targetKey)) {
      newDates.remove(targetKey);
    } else {
      newDates.add(targetKey);
    }

    final newWeek = _computeWeekDays(newDates, today);
    final newStreak = _computeStreak(newDates, today);
    final isTodayDone = newDates.contains(formatDate(today));

    state = StreakState(
      streakCount: newStreak,
      activeDates: newDates,
      currentWeekDays: newWeek,
      isTodayDone: isTodayDone,
      earnedXp: newStreak * 25,
    );

    _persistDates(newDates);
  }

  /// Set a specific date as active or inactive
  Future<void> setDayActive(DateTime targetDate, bool active) async {
    final today = _normalize(DateTime.now());
    final normTarget = _normalize(targetDate);
    final targetKey = formatDate(normTarget);

    if (normTarget.isAfter(today)) return;

    final newDates = Set<String>.from(state.activeDates);
    if (active) {
      newDates.add(targetKey);
    } else {
      newDates.remove(targetKey);
    }

    final newWeek = _computeWeekDays(newDates, today);
    final newStreak = _computeStreak(newDates, today);
    final isTodayDone = newDates.contains(formatDate(today));

    state = StreakState(
      streakCount: newStreak,
      activeDates: newDates,
      currentWeekDays: newWeek,
      isTodayDone: isTodayDone,
      earnedXp: newStreak * 25,
    );

    _persistDates(newDates);
  }

  /// Restore default 12-day streak baseline
  Future<void> restore12DayStreak() async {
    final today = _normalize(DateTime.now());
    final newDates = <String>{};
    for (int i = 0; i < 12; i++) {
      final d = today.subtract(Duration(days: i));
      newDates.add(formatDate(d));
    }

    final newWeek = _computeWeekDays(newDates, today);
    final newStreak = _computeStreak(newDates, today);

    state = StreakState(
      streakCount: newStreak,
      activeDates: newDates,
      currentWeekDays: newWeek,
      isTodayDone: true,
      earnedXp: newStreak * 25,
    );

    _persistDates(newDates);
  }

  /// Reset all streak data to empty
  Future<void> resetStreak() async {
    final today = _normalize(DateTime.now());
    final newDates = <String>{};
    final newWeek = _computeWeekDays(newDates, today);

    state = StreakState(
      streakCount: 0,
      activeDates: newDates,
      currentWeekDays: newWeek,
      isTodayDone: false,
      earnedXp: 0,
    );

    _persistDates(newDates);
  }

  Future<void> _persistDates(Set<String> dates) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kStreakDatesPrefKey, dates.toList());
      await prefs.setBool(_kStreakInitializedPrefKey, true);
    } catch (_) {
      // Ignored in test environment
    }
  }

  // ----------------------------------------------------
  // Streak & Week Calculation Engine
  // ----------------------------------------------------

  static int _computeStreak(Set<String> activeDates, DateTime today) {
    final todayKey = formatDate(today);
    final isTodayDone = activeDates.contains(todayKey);

    DateTime checkDate;
    if (isTodayDone) {
      checkDate = today;
    } else {
      // If today is not done yet, check if yesterday was done.
      // If yesterday was done, streak is active up to yesterday.
      final yesterday = today.subtract(const Duration(days: 1));
      if (activeDates.contains(formatDate(yesterday))) {
        checkDate = yesterday;
      } else {
        return 0;
      }
    }

    int streak = 0;
    while (activeDates.contains(formatDate(checkDate))) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static List<StreakDay> _computeWeekDays(Set<String> activeDates, DateTime today) {
    // Current week starting from Monday (1) to Sunday (7)
    // Dart: Monday = 1, Sunday = 7
    final monday = today.subtract(Duration(days: today.weekday - 1));

    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return List.generate(7, (i) {
      final dayDate = monday.add(Duration(days: i));
      final dateKey = formatDate(dayDate);
      final isToday = dayDate.year == today.year &&
          dayDate.month == today.month &&
          dayDate.day == today.day;
      final isFuture = dayDate.isAfter(today);
      final isDone = activeDates.contains(dateKey);

      return StreakDay(
        date: dayDate,
        dayLetter: letters[i],
        dayShortName: names[i],
        dayOfMonth: dayDate.day,
        isDone: isDone,
        isToday: isToday,
        isFuture: isFuture,
      );
    });
  }
}

final streakProvider =
    NotifierProvider<StreakNotifier, StreakState>(StreakNotifier.new);
