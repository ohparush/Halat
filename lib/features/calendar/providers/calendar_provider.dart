import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/trackable_activity.dart';
import '../../exercise/providers/exercise_provider.dart';
import '../../ai_education/providers/ai_education_provider.dart';

class CalendarState {
  final Map<DateTime, List<TrackableActivity>> activitiesByDate;
  final Set<String> activeFilters;
  final DateTime focusedDay;
  final DateTime? selectedDay;

  const CalendarState({
    this.activitiesByDate = const {},
    this.activeFilters = const {'exercise', 'ai_education'},
    required this.focusedDay,
    this.selectedDay,
  });

  CalendarState copyWith({
    Map<DateTime, List<TrackableActivity>>? activitiesByDate,
    Set<String>? activeFilters,
    DateTime? focusedDay,
    DateTime? selectedDay,
    bool clearSelectedDay = false,
  }) {
    return CalendarState(
      activitiesByDate: activitiesByDate ?? this.activitiesByDate,
      activeFilters: activeFilters ?? this.activeFilters,
      focusedDay: focusedDay ?? this.focusedDay,
      selectedDay: clearSelectedDay ? null : (selectedDay ?? this.selectedDay),
    );
  }

  List<TrackableActivity> getActivitiesForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return (activitiesByDate[key] ?? [])
        .where((a) => activeFilters.contains(a.sectionKey))
        .toList();
  }

  Map<String, List<TrackableActivity>> getActivitiesGroupedBySection(
      DateTime day) {
    final activities = getActivitiesForDay(day);
    final grouped = <String, List<TrackableActivity>>{};
    for (final activity in activities) {
      grouped.putIfAbsent(activity.sectionKey, () => []).add(activity);
    }
    return grouped;
  }
}

class CalendarNotifier extends AsyncNotifier<CalendarState> {
  @override
  Future<CalendarState> build() async {
    final exerciseState = await ref.watch(exerciseProvider.future);
    final aiState = await ref.watch(aiEducationProvider.future);

    final activitiesByDate = <DateTime, List<TrackableActivity>>{};

    void addToMap(TrackableActivity activity) {
      final key = DateTime(activity.date.year, activity.date.month, activity.date.day);
      activitiesByDate.putIfAbsent(key, () => []).add(activity);
    }

    for (final a in exerciseState.activities) {
      addToMap(a);
    }
    for (final a in aiState.activities) {
      addToMap(a);
    }

    final prev = state.valueOrNull;
    return CalendarState(
      activitiesByDate: activitiesByDate,
      activeFilters: prev?.activeFilters ?? const {'exercise', 'ai_education'},
      focusedDay: prev?.focusedDay ?? DateTime.now(),
      selectedDay: prev?.selectedDay,
    );
  }

  void toggleFilter(String sectionKey) {
    final current = state.valueOrNull;
    if (current == null) return;
    final filters = Set<String>.from(current.activeFilters);
    if (filters.contains(sectionKey)) {
      filters.remove(sectionKey);
    } else {
      filters.add(sectionKey);
    }
    state = AsyncData(current.copyWith(activeFilters: filters));
  }

  void selectDay(DateTime day) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(selectedDay: day, focusedDay: day));
  }

  void setFocusedDay(DateTime day) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(focusedDay: day));
  }
}

final calendarProvider =
    AsyncNotifierProvider<CalendarNotifier, CalendarState>(CalendarNotifier.new);
