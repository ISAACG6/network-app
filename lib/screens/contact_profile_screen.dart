import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/contact_provider.dart';
import '../models/contact.dart';
import '../models/email_history.dart';
import '../models/meeting_history.dart';

class ContactProfileScreen extends StatefulWidget {
  final String contactId;

  const ContactProfileScreen({super.key, required this.contactId});

  @override
  State<ContactProfileScreen> createState() => _ContactProfileScreenState();
}

class _ContactProfileScreenState extends State<ContactProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Contact? _contact;
  List<EmailHistory> _emails = [];
  List<MeetingHistory> _meetings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final contactProvider = Provider.of<ContactProvider>(context, listen: false);
    final contact = await contactProvider.getContact(widget.contactId);
    final emails = await contactProvider.getEmailHistory(widget.contactId);
    final meetings = await contactProvider.getMeetingHistory(widget.contactId);

    setState(() {
      _contact = contact;
      _emails = emails;
      _meetings = meetings;
      _isLoading = false;
    });
  }

  void _showAddEmailDialog() {
    final notesController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Email Note'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(DateFormat('MMM d, y').format(selectedDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setDialogState(() => selectedDate = date);
                  }
                },
              ),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (notesController.text.isNotEmpty) {
                  Provider.of<ContactProvider>(context, listen: false)
                      .addEmailHistory(
                    contactId: widget.contactId,
                    date: selectedDate,
                    notes: notesController.text,
                  );
                  Navigator.pop(context);
                  _loadData();
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddMeetingDialog() {
    final notesController = TextEditingController();
    DateTime selectedDateTime = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Meeting Note'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(DateFormat('MMM d, y - h:mm a').format(selectedDateTime)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDateTime,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                    );
                    if (time != null) {
                      setDialogState(() {
                        selectedDateTime = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    }
                  }
                },
              ),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (notesController.text.isNotEmpty) {
                  Provider.of<ContactProvider>(context, listen: false)
                      .addMeetingHistory(
                    contactId: widget.contactId,
                    dateTime: selectedDateTime,
                    notes: notesController.text,
                  );
                  Navigator.pop(context);
                  _loadData();
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_contact == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Contact not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Profile'),
      ),
      body: Column(
        children: [
          // Profile Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFD9D9D9)),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4DFFBC),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      _contact!.initials,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _contact!.fullName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF898989),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _contact!.role,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF898989),
                  ),
                ),
                Text(
                  _contact!.company,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF898989),
                  ),
                ),
                if (_contact!.referredBy.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Referred by: ${_contact!.referredBy}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF898989),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Tabs
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF4DFFBC),
            unselectedLabelColor: const Color(0xFF898989),
            indicatorColor: const Color(0xFF4DFFBC),
            tabs: const [
              Tab(text: 'Email History'),
              Tab(text: 'Meeting History'),
            ],
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildEmailHistory(),
                _buildMeetingHistory(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailHistory() {
    return Column(
      children: [
        Expanded(
          child: _emails.isEmpty
              ? const Center(
                  child: Text(
                    'No email history yet',
                    style: TextStyle(color: Color(0xFF898989)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _emails.length,
                  itemBuilder: (context, index) {
                    final email = _emails[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFD9D9D9)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.email,
                                  size: 16, color: Color(0xFF898989)),
                              const SizedBox(width: 8),
                              Text(
                                DateFormat('MMM d, y').format(email.date),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF898989),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            email.notes,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF898989),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: _showAddEmailDialog,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                  color: Color(0xFF4DFFBC),
                  width: 2,
                  style: BorderStyle.solid,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                '+ Add Email Note',
                style: TextStyle(color: Color(0xFF4DFFBC)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMeetingHistory() {
    return Column(
      children: [
        Expanded(
          child: _meetings.isEmpty
              ? const Center(
                  child: Text(
                    'No meeting history yet',
                    style: TextStyle(color: Color(0xFF898989)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _meetings.length,
                  itemBuilder: (context, index) {
                    final meeting = _meetings[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFD9D9D9)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.event,
                                  size: 16, color: Color(0xFF898989)),
                              const SizedBox(width: 8),
                              Text(
                                DateFormat('MMM d, y - h:mm a')
                                    .format(meeting.dateTime),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF898989),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            meeting.notes,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF898989),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: _showAddMeetingDialog,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                  color: Color(0xFF4DFFBC),
                  width: 2,
                  style: BorderStyle.solid,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                '+ Add Meeting Note',
                style: TextStyle(color: Color(0xFF4DFFBC)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}