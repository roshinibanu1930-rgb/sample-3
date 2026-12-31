import 'package:material_ui/material_ui.dart';

import '../models/event_item.dart';
import '../services/event_store.dart';
import '../theme/app_theme.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.store});

  final EventStore store;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    });
  }

  List<EventItem> _eventsForDay(List<EventItem> all, int month, int day) {
    return all.where((e) => e.date.month == month && e.date.day == day).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final allEvents = widget.store.events;
          final daysInMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
          final firstWeekday = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday; // 1=Mon
          final leadingBlanks = firstWeekday - 1;
          final totalCells = leadingBlanks + daysInMonth;
          final selectedEvents = _eventsForDay(
            allEvents,
            _selectedDate.month,
            _selectedDate.day,
          );
          final monthEventsCount = allEvents
              .where((e) => e.date.month == _focusedMonth.month)
              .length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Text(
                'Calendar',
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Select a date to see planned occasions',
                style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => _changeMonth(-1),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  '${_months[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '$monthEventsCount ${monthEventsCount == 1 ? 'occasion' : 'occasions'}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _changeMonth(1),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text('M', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          Text('T', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          Text('W', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          Text('T', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          Text('F', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          Text('S', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          Text('S', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: totalCells,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 4,
                        ),
                        itemBuilder: (context, index) {
                          if (index < leadingBlanks) return const SizedBox.shrink();
                          final day = index - leadingBlanks + 1;
                          final cellDate = DateTime(_focusedMonth.year, _focusedMonth.month, day);
                          final isSelected = _selectedDate.year == cellDate.year &&
                              _selectedDate.month == cellDate.month &&
                              _selectedDate.day == cellDate.day;
                          final dayEvents = _eventsForDay(allEvents, _focusedMonth.month, day);

                          return InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setState(() => _selectedDate = cellDate),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected ? AppTheme.primaryPurple : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$day',
                                    style: TextStyle(
                                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                      color: isSelected ? Colors.white : colors.onSurface,
                                    ),
                                  ),
                                  if (dayEvents.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        for (final e in dayEvents.take(3))
                                          Container(
                                            width: 5,
                                            height: 5,
                                            margin: const EdgeInsets.symmetric(horizontal: 1),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isSelected
                                                  ? Colors.white
                                                  : switch (e.occasionType) {
                                                      OccasionType.birthday => const Color(0xFFD6457A),
                                                      OccasionType.anniversary => AppTheme.primaryPurple,
                                                      OccasionType.custom => const Color(0xFF1E8E68),
                                                    },
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Scheduled Dates',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                '${_months[_selectedDate.month - 1]} ${_selectedDate.day}, ${_selectedDate.year}',
                style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              if (selectedEvents.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No occasions planned for this date.'),
                  ),
                )
              else
                for (final event in selectedEvents)
                  EventCard(
                    title: "${event.name}'s ${event.displayOccasion}",
                    dateLabel: event.dateLabel,
                    daysLeft: event.daysLeftLabel,
                    category: '${event.relationship} • ${event.displayOccasion}',
                    icon: switch (event.occasionType) {
                      OccasionType.birthday => Icons.cake_outlined,
                      OccasionType.anniversary => Icons.favorite_outline,
                      OccasionType.custom => Icons.celebration_outlined,
                    },
                    pastelColor: switch (event.occasionType) {
                      OccasionType.birthday => AppTheme.softPink,
                      OccasionType.anniversary => AppTheme.softLavender,
                      OccasionType.custom => AppTheme.softMint,
                    },
                    iconColor: switch (event.occasionType) {
                      OccasionType.birthday => const Color(0xFFD6457A),
                      OccasionType.anniversary => AppTheme.primaryPurple,
                      OccasionType.custom => const Color(0xFF1E8E68),
                    },
                    note: event.notes,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EventDetailScreen(event: event, store: widget.store),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
