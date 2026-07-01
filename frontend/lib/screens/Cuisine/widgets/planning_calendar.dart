import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class PlanningCalendar extends StatelessWidget {
  final DateTime focusedDay;
  final DateTime selectedDay;
  final OnDaySelected onDaySelected;
  final Color primaryColor;

  const PlanningCalendar({
    super.key,
    required this.focusedDay,
    required this.selectedDay,
    required this.onDaySelected,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: TableCalendar(
        focusedDay: focusedDay,
        firstDay: DateTime(2020),
        lastDay: DateTime(2030),
        startingDayOfWeek: StartingDayOfWeek.monday,
        calendarFormat: CalendarFormat.month,
        availableCalendarFormats: const {
          CalendarFormat.month: 'Mois',
        },
        selectedDayPredicate: (day) => isSameDay(day, selectedDay),
        onDaySelected: onDaySelected,
        daysOfWeekStyle: const DaysOfWeekStyle(
          weekdayStyle: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54, fontSize: 12),
          weekendStyle: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey, fontSize: 12),
        ),
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
          leftChevronIcon: Icon(Icons.chevron_left_rounded, color: primaryColor),
          rightChevronIcon: Icon(Icons.chevron_right_rounded, color: primaryColor),
        ),
        calendarStyle: CalendarStyle(
          selectedDecoration: BoxDecoration(color: primaryColor, shape: BoxShape.circle),
          todayDecoration: BoxDecoration(color: primaryColor.withOpacity(0.15), shape: BoxShape.circle),
          todayTextStyle: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
          outsideDaysVisible: true,
          outsideTextStyle: const TextStyle(color: Colors.black26),
          defaultTextStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          weekendTextStyle: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey, fontSize: 14),
        ),
      ),
    );
  }
}