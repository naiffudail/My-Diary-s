import 'package:flutter/material.dart';
import 'sql_helper.dart';
import 'notification_service.dart'; // IMPORT THIS

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _selectedDate = DateTime.now();
  List<Map<String, dynamic>> _allReminders = [];
  bool _isLoading = true;

  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  void _loadReminders() async {
    final data = await SQLHelper.getReminders();
    setState(() {
      _allReminders = data;
      _isLoading = false;
    });
  }

  String _getDateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  List<Map<String, dynamic>> _getRemindersForSelectedDate() {
    final targetKey = _getDateKey(_selectedDate);
    return _allReminders.where((item) => item['dateKey'] == targetKey).toList();
  }

  void _showNoteForm(int? reminderId, String? existingText) {
    final dateKey = _getDateKey(_selectedDate);
    _noteController.text = existingText ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.edit_note, color: Colors.amber[700]),
            const SizedBox(width: 8),
            Text(reminderId == null ? 'Add Reminder' : 'Edit Reminder'),
          ],
        ),
        content: TextField(
          controller: _noteController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Enter your reminder here...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber[700], 
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              final text = _noteController.text.trim();
              if (text.isEmpty) return;

              // 1. Pick time for notification dispatch
              if (!context.mounted) return;
              final TimeOfDay? pickedTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.now(),
                helpText: 'Select Reminder Alert Time',
              );

              // Fallback default time if cancelled out
              final finalTime = pickedTime ?? const TimeOfDay(hour: 9, minute: 0);

              final DateTime localScheduleTimestamp = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                _selectedDate.day,
                finalTime.hour,
                finalTime.minute,
              );

              // 2. Commit metadata safely down to SQL database
              final dbRowId = await SQLHelper.saveReminder(reminderId, dateKey, text);
              final targetNotificationId = reminderId ?? dbRowId;

              // 3. Register Alarm Schedule inside OS Framework
              await NotificationService.scheduleNotification(
                id: targetNotificationId,
                title: '📅 Calendar Reminder!',
                body: text,
                scheduledDate: localScheduleTimestamp,
              );

              _loadReminders(); 
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Save & Set Time', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteReminder(int reminderId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red),
              SizedBox(width: 10),
              Text('Delete Reminder?', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text('Are you sure you want to permanently delete this reminder bar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), 
              child: Text(
                'Cancel', 
                style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                Navigator.of(context).pop(); 
                
                // Clear notification schedule on system level
                await NotificationService.cancelNotification(reminderId);
                
                // Delete row data from SQLite storage file
                await SQLHelper.deleteReminder(reminderId); 
                _loadReminders(); 

                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Reminder deleted safely.'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Colors.amber[900],
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateKey = _getDateKey(_selectedDate);
    final activeReminders = _getRemindersForSelectedDate();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Calendar', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.white,
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CalendarDatePicker(
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                        onDateChanged: (date) {
                          setState(() {
                            _selectedDate = date;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Reminders for $dateKey',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      if (activeReminders.isNotEmpty)
                        IconButton(
                          icon: Icon(Icons.add_circle, color: Colors.amber[700], size: 28),
                          onPressed: () => _showNoteForm(null, null),
                        ),
                    ],
                  ),
                  const Divider(height: 10),
                  Expanded(
                    child: activeReminders.isNotEmpty
                        ? ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            itemCount: activeReminders.length,
                            itemBuilder: (context, index) {
                              final item = activeReminders[index];
                              return Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    gradient: LinearGradient(
                                      colors: [Colors.amber.withOpacity(0.08), Colors.white],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.amber.withOpacity(0.2),
                                      child: Icon(Icons.notifications_active, color: Colors.amber[900], size: 20),
                                    ),
                                    title: Text(
                                      item['text'],
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: Icon(Icons.edit_outlined, color: Colors.amber[700], size: 22),
                                          onPressed: () => _showNoteForm(item['id'], item['text']),
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.delete_outline, color: Colors.red[400], size: 22),
                                          onPressed: () => _confirmDeleteReminder(item['id']),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.notifications_none, size: 48, color: Colors.grey[400]),
                                const SizedBox(height: 8),
                                Text(
                                  'No notes or reminders set for today.',
                                  style: TextStyle(color: Colors.grey[500], fontStyle: FontStyle.italic),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber[700],
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: () => _showNoteForm(null, null),
                                  icon: const Icon(Icons.add_alert),
                                  label: const Text('Add Reminder', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ),
                  )
                ],
              ),
            ),
    );
  }
}