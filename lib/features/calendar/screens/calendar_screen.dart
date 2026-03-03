import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/constants/section_config.dart';
import '../providers/calendar_provider.dart';
import '../widgets/day_detail_panel.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendarAsync = ref.watch(calendarProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: calendarAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (state) {
          return Column(
            children: [
              // Filter chips
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: SectionConfig.sections
                      .where((s) => s.isPhase1)
                      .map((section) {
                    final active = state.activeFilters.contains(section.key);
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        label: Text(section.name),
                        avatar: Icon(section.icon,
                            size: 18,
                            color: active ? Colors.white : section.color),
                        selected: active,
                        selectedColor: section.color,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : null,
                        ),
                        onSelected: (_) {
                          ref
                              .read(calendarProvider.notifier)
                              .toggleFilter(section.key);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Calendar
              TableCalendar(
                firstDay: DateTime(2024, 1, 1),
                lastDay: DateTime(2030, 12, 31),
                focusedDay: state.focusedDay,
                selectedDayPredicate: (day) =>
                    state.selectedDay != null &&
                    isSameDay(state.selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  ref.read(calendarProvider.notifier).selectDay(selectedDay);
                },
                onPageChanged: (focusedDay) {
                  ref.read(calendarProvider.notifier).setFocusedDay(focusedDay);
                },
                calendarStyle: const CalendarStyle(
                  markersMaxCount: 3,
                  markerSize: 6,
                ),
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, day, events) {
                    final activities = state.getActivitiesForDay(day);
                    if (activities.isEmpty) return null;

                    final sectionKeys = activities
                        .map((a) => a.sectionKey)
                        .toSet()
                        .toList();

                    return Positioned(
                      bottom: 1,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: sectionKeys.take(3).map((key) {
                          final section = SectionConfig.getByKey(key);
                          return Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: section.color,
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),

              const Divider(),

              // Day detail
              Expanded(
                child: state.selectedDay != null
                    ? SingleChildScrollView(
                        child: DayDetailPanel(
                          day: state.selectedDay!,
                          activitiesBySection:
                              state.getActivitiesGroupedBySection(
                                  state.selectedDay!),
                        ),
                      )
                    : const Center(
                        child: Text('Select a day to view activities'),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
