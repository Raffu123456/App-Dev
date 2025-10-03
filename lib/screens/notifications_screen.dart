import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final TaskService _taskService = TaskService();
  bool _pushNotificationsEnabled = true;
  bool _emailNotificationsEnabled = false;
  bool _urgentOnlyMode = false;
  int _reminderHours = 24;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Push Notifications'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notification Settings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Push Notifications'),
                    subtitle: const Text('Receive notifications on your device'),
                    value: _pushNotificationsEnabled,
                    onChanged: (value) {
                      setState(() {
                        _pushNotificationsEnabled = value;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Email Notifications'),
                    subtitle: const Text('Receive notifications via email'),
                    value: _emailNotificationsEnabled,
                    onChanged: (value) {
                      setState(() {
                        _emailNotificationsEnabled = value;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Urgent Only Mode'),
                    subtitle: const Text('Only receive urgent notifications'),
                    value: _urgentOnlyMode,
                    onChanged: (value) {
                      setState(() {
                        _urgentOnlyMode = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reminder Settings',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    const Text('Remind me before deadline:'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _reminderHours,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('1 hour')),
                        DropdownMenuItem(value: 6, child: Text('6 hours')),
                        DropdownMenuItem(value: 12, child: Text('12 hours')),
                        DropdownMenuItem(value: 24, child: Text('1 day')),
                        DropdownMenuItem(value: 48, child: Text('2 days')),
                        DropdownMenuItem(value: 168, child: Text('1 week')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _reminderHours = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            const Text(
              'Recent Notifications',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            AnimatedBuilder(
              animation: _taskService,
              builder: (context, child) {
                final upcomingTasks = _getUpcomingTasks();
                
                if (upcomingTasks.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.notifications_none, size: 48, color: Colors.grey),
                            SizedBox(height: 8),
                            Text(
                              'No recent notifications',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                
                return Column(
                  children: upcomingTasks.map((task) {
                    final daysUntilDue = task.dueDate.difference(DateTime.now()).inDays;
                    final isUrgent = daysUntilDue <= 1;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isUrgent ? Colors.red : Colors.orange,
                          child: Icon(
                            isUrgent ? Icons.warning : Icons.schedule,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(task.title),
                        subtitle: Text(
                          daysUntilDue == 0
                              ? 'Due today!'
                              : daysUntilDue == 1
                                  ? 'Due tomorrow'
                                  : 'Due in $daysUntilDue days',
                        ),
                        trailing: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: task.subjectColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            
            const SizedBox(height: 24),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _testNotification,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Test Notification'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Task> _getUpcomingTasks() {
    final now = DateTime.now();
    return _taskService.tasks
        .where((task) => 
            task.status != TaskStatus.completed &&
            task.dueDate.isAfter(now) &&
            task.dueDate.difference(now).inDays <= 7)
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  void _testNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.notifications, color: Colors.white),
            SizedBox(width: 8),
            Text('Test notification sent!'),
          ],
        ),
        backgroundColor: Colors.deepPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}