import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';
import '../models/contact.dart';
import '../models/email_history.dart';
import '../models/meeting_history.dart';
import '../models/calendar_event.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('network_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE tasks (
        id $idType,
        title $textType,
        completed $intType,
        createdAt $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE contacts (
        id $idType,
        firstName $textType,
        lastName $textType,
        company $textType,
        role $textType,
        referredBy $textType,
        createdAt $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE email_history (
        id $idType,
        contactId $textType,
        date $textType,
        notes $textType,
        FOREIGN KEY (contactId) REFERENCES contacts (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE meeting_history (
        id $idType,
        contactId $textType,
        dateTime $textType,
        notes $textType,
        FOREIGN KEY (contactId) REFERENCES contacts (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE calendar_events (
        id $idType,
        title $textType,
        dateTime $textType,
        contactId TEXT,
        notes TEXT,
        FOREIGN KEY (contactId) REFERENCES contacts (id) ON DELETE SET NULL
      )
    ''');
  }

  // Task CRUD
  Future<Task> createTask(Task task) async {
    final db = await instance.database;
    await db.insert('tasks', task.toMap());
    return task;
  }

  Future<List<Task>> readAllTasks() async {
    final db = await instance.database;
    const orderBy = 'createdAt DESC';
    final result = await db.query('tasks', orderBy: orderBy);
    return result.map((json) => Task.fromMap(json)).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await instance.database;
    return db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(String id) async {
    final db = await instance.database;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Contact CRUD
  Future<Contact> createContact(Contact contact) async {
    final db = await instance.database;
    await db.insert('contacts', contact.toMap());
    return contact;
  }

  Future<List<Contact>> readAllContacts() async {
    final db = await instance.database;
    const orderBy = 'firstName ASC';
    final result = await db.query('contacts', orderBy: orderBy);
    return result.map((json) => Contact.fromMap(json)).toList();
  }

  Future<Contact?> readContact(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Contact.fromMap(maps.first);
    } else {
      return null;
    }
  }

  Future<int> updateContact(Contact contact) async {
    final db = await instance.database;
    return db.update(
      'contacts',
      contact.toMap(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  Future<int> deleteContact(String id) async {
    final db = await instance.database;
    return await db.delete(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Email History CRUD
  Future<EmailHistory> createEmailHistory(EmailHistory email) async {
    final db = await instance.database;
    await db.insert('email_history', email.toMap());
    return email;
  }

  Future<List<EmailHistory>> readEmailHistoryForContact(String contactId) async {
    final db = await instance.database;
    final result = await db.query(
      'email_history',
      where: 'contactId = ?',
      whereArgs: [contactId],
      orderBy: 'date DESC',
    );
    return result.map((json) => EmailHistory.fromMap(json)).toList();
  }

  Future<int> deleteEmailHistory(String id) async {
    final db = await instance.database;
    return await db.delete(
      'email_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Meeting History CRUD
  Future<MeetingHistory> createMeetingHistory(MeetingHistory meeting) async {
    final db = await instance.database;
    await db.insert('meeting_history', meeting.toMap());
    return meeting;
  }

  Future<List<MeetingHistory>> readMeetingHistoryForContact(String contactId) async {
    final db = await instance.database;
    final result = await db.query(
      'meeting_history',
      where: 'contactId = ?',
      whereArgs: [contactId],
      orderBy: 'dateTime DESC',
    );
    return result.map((json) => MeetingHistory.fromMap(json)).toList();
  }

  Future<int> deleteMeetingHistory(String id) async {
    final db = await instance.database;
    return await db.delete(
      'meeting_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Calendar Event CRUD
  Future<CalendarEvent> createCalendarEvent(CalendarEvent event) async {
    final db = await instance.database;
    await db.insert('calendar_events', event.toMap());
    return event;
  }

  Future<List<CalendarEvent>> readAllCalendarEvents() async {
    final db = await instance.database;
    const orderBy = 'dateTime ASC';
    final result = await db.query('calendar_events', orderBy: orderBy);
    return result.map((json) => CalendarEvent.fromMap(json)).toList();
  }

  Future<int> updateCalendarEvent(CalendarEvent event) async {
    final db = await instance.database;
    return db.update(
      'calendar_events',
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  Future<int> deleteCalendarEvent(String id) async {
    final db = await instance.database;
    return await db.delete(
      'calendar_events',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}