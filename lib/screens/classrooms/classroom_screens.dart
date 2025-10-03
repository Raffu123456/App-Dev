import 'package:flutter/material.dart';
import '../../services/task_service.dart';
import '../../models/user.dart';
import '../../models/task.dart';
import '../../models/classroom.dart';

class ClassroomListScreen extends StatelessWidget {
  final TaskService service = TaskService();
  ClassroomListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        final me = service.currentUser;
        final classes = service.getClassroomsForCurrentUser();
        return Scaffold(
          appBar: AppBar(
            title: const Text('Classrooms'),
            backgroundColor: Colors.white,
            foregroundColor: Colors.deepPurple,
            elevation: 0,
            actions: [
              PopupMenuButton<User>(
                icon: const Icon(Icons.person),
                itemBuilder: (context) => service.users
                    .map((u) => PopupMenuItem(
                          value: u,
                          child: Text('${u.name} (${u.role.name})'),
                        ))
                    .toList(),
                onSelected: (u) => service.setCurrentUser(u),
              )
            ],
          ),
          floatingActionButton: me?.role == UserRole.teacher
              ? FloatingActionButton(
                  onPressed: () => _showCreateClassroomDialog(context),
                  backgroundColor: Colors.deepPurple,
                  child: const Icon(Icons.add, color: Colors.white),
                )
              : null,
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (me?.role == UserRole.student) _JoinByCodeCard(service: service),
                const SizedBox(height: 8),
                Expanded(
                  child: classes.isEmpty
                      ? const Center(
                          child: Text('No classrooms yet'),
                        )
                      : ListView.builder(
                          itemCount: classes.length,
                          itemBuilder: (context, index) {
                            final c = classes[index];
                            return Card(
                              child: ListTile(
                                title: Text(c.name),
                                subtitle: Text('Code: ${c.code}'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ClassroomDetailScreen(classroom: c),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCreateClassroomDialog(BuildContext context) {
    final nameCtl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Classroom'),
        content: TextField(
          controller: nameCtl,
          decoration: const InputDecoration(
            labelText: 'Classroom name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtl.text.trim().isNotEmpty) {
                service.createClassroom(name: nameCtl.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _JoinByCodeCard extends StatefulWidget {
  final TaskService service;
  const _JoinByCodeCard({required this.service});

  @override
  State<_JoinByCodeCard> createState() => _JoinByCodeCardState();
}

class _JoinByCodeCardState extends State<_JoinByCodeCard> {
  final codeCtl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: codeCtl,
                decoration: const InputDecoration(
                  labelText: 'Enter join code',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                if (codeCtl.text.trim().isNotEmpty) {
                  widget.service.joinClassroomByCode(codeCtl.text.trim());
                  codeCtl.clear();
                }
              },
              child: const Text('Join'),
            ),
          ],
        ),
      ),
    );
  }
}

class ClassroomDetailScreen extends StatelessWidget {
  final Classroom classroom;
  final TaskService service = TaskService();
  ClassroomDetailScreen({super.key, required this.classroom});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        final me = service.currentUser;
        final students = service.getStudentsInClassroom(classroom.id);
        final classTasks = service.tasks
            .where((t) => t.classroomId == classroom.id)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(classroom.name),
            backgroundColor: Colors.white,
            foregroundColor: Colors.deepPurple,
            actions: [
              if (me?.role == UserRole.teacher)
                IconButton(
                  onPressed: () => _showCreateTaskDialog(context, students),
                  icon: const Icon(Icons.add_task),
                )
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Class code: ${classroom.code}', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 12),
                const Text('Students', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                students.isEmpty
                    ? const Text('No students yet')
                    : Wrap(
                        spacing: 8,
                        children: students
                            .map((s) => Chip(label: Text(s.name)))
                            .toList(),
                      ),
                const Divider(height: 32),
                const Text('Tasks & Assignments', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Expanded(
                  child: classTasks.isEmpty
                      ? const Center(child: Text('No tasks yet'))
                      : ListView.builder(
                          itemCount: classTasks.length,
                          itemBuilder: (context, index) {
                            final t = classTasks[index];
                            final targeted = t.assignedStudentIds.isNotEmpty
                                ? 'Targeted to ${t.assignedStudentIds.length} student(s)'
                                : 'Assigned to entire class';
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(backgroundColor: t.subjectColor),
                                title: Text(t.title),
                                subtitle: Text('${t.subject} • Due: ${t.dueDate.day}/${t.dueDate.month}/${t.dueDate.year}\n$targeted'),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCreateTaskDialog(BuildContext context, List<User> students) {
    final titleCtl = TextEditingController();
    final descCtl = TextEditingController();
    String? subjectName;
    DateTime due = DateTime.now().add(const Duration(days: 3));
    TaskPriority priority = TaskPriority.medium;
    final selectedStudentIds = <String>{};

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create Task/Assignment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleCtl,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: subjectName,
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                    border: OutlineInputBorder(),
                  ),
                  items: service.subjects
                      .map((s) => DropdownMenuItem(
                            value: s.name,
                            child: Row(
                              children: [
                                Container(width: 14, height: 14, decoration: BoxDecoration(color: s.color, shape: BoxShape.circle)),
                                const SizedBox(width: 6),
                                Text(s.name),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => subjectName = v),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Due date'),
                  subtitle: Text('${due.day}/${due.month}/${due.year}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: due,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (d != null) setState(() => due = d);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<TaskPriority>(
                  value: priority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: TaskPriority.values
                      .map((p) => DropdownMenuItem(value: p, child: Text(p.name.toUpperCase())))
                      .toList(),
                  onChanged: (v) => setState(() => priority = v ?? TaskPriority.medium),
                ),
                const SizedBox(height: 16),
                const Text('Assign to students (leave empty for entire class):', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (students.isEmpty)
                  const Text('No students in class yet')
                else
                  SizedBox(
                    width: 400,
                    height: 160,
                    child: ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final s = students[index];
                        final selected = selectedStudentIds.contains(s.id);
                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.name),
                          value: selected,
                          onChanged: (val) {
                            setState(() {
                              if (val == true) {
                                selectedStudentIds.add(s.id);
                              } else {
                                selectedStudentIds.remove(s.id);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtl.text.trim().isEmpty || subjectName == null) return;
                final subject = service.subjects.firstWhere((s) => s.name == subjectName);
                final task = Task(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleCtl.text.trim(),
                  description: descCtl.text.trim(),
                  subject: subjectName!,
                  dueDate: due,
                  priority: priority,
                  subjectColor: subject.color,
                  classroomId: classroom.id,
                  assignedStudentIds: selectedStudentIds.toList(),
                  createdAt: DateTime.now(),
                );
                service.addTask(task);
                Navigator.pop(context);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}
