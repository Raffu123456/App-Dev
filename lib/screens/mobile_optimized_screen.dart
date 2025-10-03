// ignore_for_file: unrelated_type_equality_checks

import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../models/user.dart';

class MobileOptimizedScreen extends StatefulWidget {
  const MobileOptimizedScreen({super.key});

  @override
  State<MobileOptimizedScreen> createState() => _MobileOptimizedScreenState();
}

class _MobileOptimizedScreenState extends State<MobileOptimizedScreen>
    with SingleTickerProviderStateMixin {
  final TaskService _taskService = TaskService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mobile Dashboard'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.deepPurple,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.deepPurple,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.deepPurple,
          tabs: const [
            Tab(icon: Icon(Icons.today), text: 'Today'),
            Tab(icon: Icon(Icons.list), text: 'All Tasks'),
            Tab(icon: Icon(Icons.analytics), text: 'Stats'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTodayView(),
          _buildAllTasksView(),
          _buildStatsView(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Quick add task functionality
          _showQuickAddDialog();
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTodayView() {
    return AnimatedBuilder(
      animation: _taskService,
      builder: (context, child) {
        final me = _taskService.currentUser;
        final todayTasks = _taskService.getTasksByDate(
          DateTime.now(),
          forStudentId: me?.role == UserRole.student ? me!.id : null,
        );
        final filteredAll = _taskService.tasks.where((task) {
          if (me?.role == UserRole.student) {
            final joined = _taskService.memberships
                .where((m) => m.userId == me!.id)
                .map((m) => m.classroomId)
                .toSet();
            if (task.classroomId == null || !joined.contains(task.classroomId)) {
              return false;
            }
            if (task.assignedStudentIds.isNotEmpty && !task.assignedStudentIds.contains(me!.id)) {
              return false;
            }
          }
          return true;
        }).toList();
        final upcomingTasks = filteredAll
            .where((task) => 
                task.dueDate.isAfter(DateTime.now()) &&
                task.dueDate.isBefore(DateTime.now().add(const Duration(days: 3))) &&
                task.status != TaskStatus.completed)
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quick stats
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Due Today',
                      todayTasks.length.toString(),
                      Colors.red,
                      Icons.today,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Upcoming',
                      upcomingTasks.length.toString(),
                      Colors.orange,
                      Icons.schedule,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Today's tasks
              const Text(
                'Due Today',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              if (todayTasks.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.check_circle, size: 48, color: Colors.green),
                          SizedBox(height: 8),
                          Text('No tasks due today!'),
                        ],
                      ),
                    ),
                  ),
                )
              else
                ...todayTasks.map((task) => _buildMobileTaskCard(task)),

              const SizedBox(height: 24),

              // Upcoming tasks
              const Text(
                'Upcoming (Next 3 Days)',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              if (upcomingTasks.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text('No upcoming tasks'),
                    ),
                  ),
                )
              else
                ...upcomingTasks.take(5).map((task) => _buildMobileTaskCard(task)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAllTasksView() {
    return AnimatedBuilder(
      animation: _taskService,
      builder: (context, child) {
        final me = _taskService.currentUser;
        final allTasks = _taskService.tasks.where((task) {
          if (me?.role == UserRole.student) {
            final joined = _taskService.memberships
                .where((m) => m.userId == me!.id)
                .map((m) => m.classroomId)
                .toSet();
            if (task.classroomId == null || !joined.contains(task.classroomId)) {
              return false;
            }
            if (task.assignedStudentIds.isNotEmpty && !task.assignedStudentIds.contains(me!.id)) {
              return false;
            }
          }
          return true;
        }).toList();
        
        if (allTasks.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.task_alt, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No tasks yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: allTasks.length,
          itemBuilder: (context, index) {
            return _buildMobileTaskCard(allTasks[index]);
          },
        );
      },
    );
  }

  Widget _buildStatsView() {
    return AnimatedBuilder(
      animation: _taskService,
      builder: (context, child) {
        final me = _taskService.currentUser;
        final allTasks = _taskService.tasks.where((task) {
          if (me?.role == UserRole.student) {
            final joined = _taskService.memberships
                .where((m) => m.userId == me!.id)
                .map((m) => m.classroomId)
                .toSet();
            if (task.classroomId == null || !joined.contains(task.classroomId)) {
              return false;
            }
            if (task.assignedStudentIds.isNotEmpty && !task.assignedStudentIds.contains(me!.id)) {
              return false;
            }
          }
          return true;
        }).toList();
        final completedTasks = allTasks.where((t) => t.status == TaskStatus.completed).length;
        final pendingTasks = allTasks.where((t) => t.status == TaskStatus.pending).length;
        final overdueTasks = allTasks.where((t) => 
            t.status != TaskStatus.completed && 
            t.dueDate.isBefore(DateTime.now())).length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Task Statistics',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // Overview cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Total Tasks',
                      allTasks.length.toString(),
                      Colors.blue,
                      Icons.task,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Completed',
                      completedTasks.toString(),
                      Colors.green,
                      Icons.check_circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Pending',
                      pendingTasks.toString(),
                      Colors.orange,
                      Icons.pending,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Overdue',
                      overdueTasks.toString(),
                      Colors.red,
                      Icons.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Completion rate
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Completion Rate',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: allTasks.isEmpty ? 0 : completedTasks / allTasks.length,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        allTasks.isEmpty 
                            ? '0%' 
                            : '${((completedTasks / allTasks.length) * 100).toInt()}%',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Subject breakdown
              const Text(
                'Tasks by Subject',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              ..._taskService.subjects.map((subject) {
                final subjectTasks = allTasks.where((t) => t.subject == subject.name).length;
                return Card(
                  child: ListTile(
                    leading: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: subject.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(subject.name),
                    trailing: Text(
                      subjectTasks.toString(),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileTaskCard(Task task) {
    final isOverdue = task.dueDate.isBefore(DateTime.now()) && 
                     task.status != TaskStatus.completed;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: GestureDetector(
          onTap: () => _taskService.toggleTaskStatus(task.id),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: task.status == TaskStatus.completed 
                  ? Colors.green 
                  : Colors.transparent,
              border: Border.all(
                color: task.status == TaskStatus.completed 
                    ? Colors.green 
                    : Colors.grey,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: task.status == TaskStatus.completed
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : null,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.status == TaskStatus.completed
                ? TextDecoration.lineThrough
                : null,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${task.subject} • ${task.priority.name.toUpperCase()}'),
            Text(
              'Due: ${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
              style: TextStyle(
                color: isOverdue ? Colors.red : Colors.grey[600],
                fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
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
  }

  void _showQuickAddDialog() {
    final titleController = TextEditingController();
    String? selectedSubject;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quick Add Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedSubject,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
              items: _taskService.subjects.map((subject) {
                return DropdownMenuItem(
                  value: subject.name,
                  child: Text(subject.name),
                );
              }).toList(),
              onChanged: (value) {
                selectedSubject = value;
              },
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
              if (titleController.text.isNotEmpty && selectedSubject != null) {
                final subject = _taskService.subjects
                    .firstWhere((s) => s.name == selectedSubject);

                final task = Task(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  description: 'Quick added task',
                  subject: selectedSubject!,
                  dueDate: DateTime.now().add(const Duration(days: 1)),
                  priority: TaskPriority.medium,
                  subjectColor: subject.color,
                  createdAt: DateTime.now(),
                );

                _taskService.addTask(task);
                Navigator.pop(context);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Task added quickly!')),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}