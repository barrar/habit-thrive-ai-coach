import 'package:flutter/material.dart';

class QuietHours {
  const QuietHours({required this.startMinutes, required this.endMinutes});

  final int startMinutes;
  final int endMinutes;

  bool contains(DateTime time) {
    final minutes = time.hour * 60 + time.minute;
    if (startMinutes == endMinutes) {
      return false;
    }
    if (startMinutes < endMinutes) {
      return minutes >= startMinutes && minutes < endMinutes;
    }
    return minutes >= startMinutes || minutes < endMinutes;
  }
}

TimeOfDay timeOfDayFromMinutes(int minutes) {
  final normalized = minutes % (24 * 60);
  return TimeOfDay(hour: normalized ~/ 60, minute: normalized % 60);
}

String formatTimeOfDay(TimeOfDay time) {
  final hour = time.hourOfPeriod.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  final suffix = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour:$minute $suffix';
}
