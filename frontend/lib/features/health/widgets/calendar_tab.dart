// lib/features/health/widgets/calendar_tab.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/config/theme.dart';
import '../models/health_event.dart';

class CalendarTab extends StatefulWidget {
  const CalendarTab({
    super.key,
    required this.events,
    required this.onEventTap,
  });

  final Map<DateTime, List<HealthEvent>> events;
  final Function(HealthEvent) onEventTap;

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TableCalendar(
            firstDay: DateTime(2020),
            lastDay: DateTime(2030),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            calendarFormat: _calendarFormat,
            onFormatChanged: (format) {
              setState(() => _calendarFormat = format);
            },
            eventLoader: (day) {
              final key = DateTime(day.year, day.month, day.day);
              return widget.events[key] ?? [];
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: AppTheme.primaryGreen,
                shape: BoxShape.circle,
              ),
              markersMaxCount: 3,
              markerDecoration: BoxDecoration(
                color: AppTheme.warningOrange,
                shape: BoxShape.circle,
              ),
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
            ),
          ),
        ),
        Expanded(
          child: _buildEventsForDay(_selectedDay),
        ),
      ],
    );
  }

  Widget _buildEventsForDay(DateTime day) {
    final events = widget.events[DateTime(day.year, day.month, day.day)] ?? [];

    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Nenhum evento para este dia',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) => _buildEventCard(events[index]),
    );
  }

  Widget _buildEventCard(HealthEvent event) {
  Color cardColor;
  IconData icon;

  switch (event.badge) {
    case 'warning':
      cardColor = AppTheme.warningOrange;
      icon = Icons.warning_amber;
      break;
    case 'success':
      cardColor = AppTheme.primaryGreen;
      icon = Icons.check_circle;
      break;
    case 'danger':
      cardColor = AppTheme.errorRed;
      icon = Icons.error;
      break;
    default:
      cardColor = AppTheme.secondaryBlue;
      icon = Icons.info;
  }

  return Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      leading: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: cardColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: cardColor),
      ),
      title: Text(
        event.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Animal: ${event.animal}'),
          if (event.veterinarian != null)
            Text('Veterinário: ${event.veterinarian}'),
          if (event.registeredBy != null)
            Text('Registrado por: ${event.registeredBy}'),
          Text('Status: ${event.status}'),
        ],
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: cardColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          event.status,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: cardColor,
          ),
        ),
      ),
      onTap: () => widget.onEventTap(event),
    ),
  );
}
}