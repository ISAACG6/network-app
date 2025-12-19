import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/calendar_event.dart';
import '../services/database_service.dart';

class CalendarProvider extends ChangeNotifier {
  List<CalendarEvent> _events = [];
  DateTime _selectedDay = DateTime.now();
  final _uuid = const Uuid();

  List<CalendarEvent> get events => _events;
  DateTime get selectedDay => _selectedDay;

  List<CalendarEvent> getEventsForDay(DateTime day) {
    return _events.where((event) {
      return event.dateTime.year == day.year &&
          event.dateTime.month == day.month &&
          event.dateTime.day == day.day;
    }).toList();
  }

  CalendarProvider() {
    loadEvents();
  }

  Future<void> loadEvents() async {
    _events = await DatabaseService.instance.readAllCalendarEvents();
    notifyListeners();
  }

  void setSelectedDay(DateTime day) {
    _selectedDay = day;
    notifyListeners();
  }

  Future<void> addEvent({
    required String title,
    required DateTime dateTime,
    String? contactId,
    String notes = '',
  }) async {
    final event = CalendarEvent(
      id: _uuid.v4(),
      title: title,
      dateTime: dateTime,
      contactId: contactId,
      notes: notes,
    );

    await DatabaseService.instance.createCalendarEvent(event);
    _events.add(event);
    notifyListeners();
  }

  Future<void> updateEvent(CalendarEvent event) async {
    await DatabaseService.instance.updateCalendarEvent(event);
    final index = _events.indexWhere((e) => e.id == event.id);
    if (index != -1) {
      _events[index] = event;
      notifyListeners();
    }
  }

  Future<void> deleteEvent(String id) async {
    await DatabaseService.instance.deleteCalendarEvent(id);
    _events.removeWhere((event) => event.id == id);
    notifyListeners();
  }
}