import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/contact.dart';
import '../models/email_history.dart';
import '../models/meeting_history.dart';
import '../services/database_service.dart';

class ContactProvider extends ChangeNotifier {
  List<Contact> _contacts = [];
  final _uuid = const Uuid();

  List<Contact> get contacts => _contacts;

  ContactProvider() {
    loadContacts();
  }

  Future<void> loadContacts() async {
    _contacts = await DatabaseService.instance.readAllContacts();
    notifyListeners();
  }

  Future<void> addContact({
    required String firstName,
    required String lastName,
    required String company,
    required String role,
    required String referredBy,
  }) async {
    final contact = Contact(
      id: _uuid.v4(),
      firstName: firstName,
      lastName: lastName,
      company: company,
      role: role,
      referredBy: referredBy,
      createdAt: DateTime.now(),
    );

    await DatabaseService.instance.createContact(contact);
    _contacts.add(contact);
    notifyListeners();
  }

  Future<void> updateContact(Contact contact) async {
    await DatabaseService.instance.updateContact(contact);
    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      _contacts[index] = contact;
      notifyListeners();
    }
  }

  Future<void> deleteContact(String id) async {
    await DatabaseService.instance.deleteContact(id);
    _contacts.removeWhere((contact) => contact.id == id);
    notifyListeners();
  }

  Future<Contact?> getContact(String id) async {
    return await DatabaseService.instance.readContact(id);
  }

  // Email History
  Future<void> addEmailHistory({
    required String contactId,
    required DateTime date,
    required String notes,
  }) async {
    final email = EmailHistory(
      id: _uuid.v4(),
      contactId: contactId,
      date: date,
      notes: notes,
    );

    await DatabaseService.instance.createEmailHistory(email);
    notifyListeners();
  }

  Future<List<EmailHistory>> getEmailHistory(String contactId) async {
    return await DatabaseService.instance.readEmailHistoryForContact(contactId);
  }

  Future<void> deleteEmailHistory(String id) async {
    await DatabaseService.instance.deleteEmailHistory(id);
    notifyListeners();
  }

  // Meeting History
  Future<void> addMeetingHistory({
    required String contactId,
    required DateTime dateTime,
    required String notes,
  }) async {
    final meeting = MeetingHistory(
      id: _uuid.v4(),
      contactId: contactId,
      dateTime: dateTime,
      notes: notes,
    );

    await DatabaseService.instance.createMeetingHistory(meeting);
    notifyListeners();
  }

  Future<List<MeetingHistory>> getMeetingHistory(String contactId) async {
    return await DatabaseService.instance.readMeetingHistoryForContact(contactId);
  }

  Future<void> deleteMeetingHistory(String id) async {
    await DatabaseService.instance.deleteMeetingHistory(id);
    notifyListeners();
  }
}