import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../models/classroom.dart';

class TaskService extends ChangeNotifier {
  static final TaskService _instance = TaskService._internal();
  factory TaskService() => _instance;
  TaskService._internal() {
    // Default current user for demo purposes (a teacher). In a real app, set this on login.
    _currentUser = _users.firstWhere((u) => u.role == UserRole.teacher);
  }

  // Core data
  final List<Task> _tasks = [];
  final _subjects = [
    Subject(name: 'IAS 1', color: Colors.blue, teacher: 'Dr. Smith'),
    Subject(name: 'Mobile Application Development', color: Colors.purple, teacher: 'Prof. Johnson'),
    Subject(name: 'Research Method', color: Colors.green, teacher: 'Dr. Brown'),
    Subject(name: 'Database Administration', color: Colors.orange, teacher: 'Prof. Davis'),
    Subject(name: 'Emerging Web Dev Tools', color: Colors.teal, teacher: 'Dr. Wilson'),
    Subject(name: 'Event Driven Programming', color: Colors.red, teacher: 'Prof. Taylor'),
  ];

  final List<Announcement> _announcements = [
    Announcement(
      id: '1',
      title: 'Math Quiz Next Week',
      content: 'There will be a quiz on algebra next Tuesday. Please review chapters 5-7.',
      teacher: 'Dr. Smith',
      subject: 'Mathematics',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      isUrgent: true,
    ),
    Announcement(
      id: '2',
      title: 'Science Project Due Date Extended',
      content: 'The science project deadline has been extended to next Friday.',
      teacher: 'Prof. Johnson',
      subject: 'Science',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  // Classroom and users
  final List<Classroom> _classrooms = [];
  final List<ClassroomMembership> _memberships = [];

  // Simple in-memory directory of users for demo
  final List<User> _users = const [
    User(id: 't1', name: 'Teacher Alice', role: UserRole.teacher),
    User(id: 't2', name: 'Teacher Bob', role: UserRole.teacher),
    User(id: 's1', name: 'Student John', role: UserRole.student),
    User(id: 's2', name: 'Student Mary', role: UserRole.student),
    User(id: 's3', name: 'Student Leo', role: UserRole.student),
    User(id: 's4', name: 'Student Mia', role: UserRole.student),
  ];

  User? _currentUser;

  // Getters
  List<Task> get tasks => List.unmodifiable(_tasks);
  List<Subject> get subjects => List.unmodifiable(_subjects);
  List<Announcement> get announcements => List.unmodifiable(_announcements);

  List<User> get users => List.unmodifiable(_users);
  User? get currentUser => _currentUser;

  List<Classroom> get classrooms => List.unmodifiable(_classrooms);
  List<ClassroomMembership> get memberships => List.unmodifiable(_memberships);

  // User/session
  void setCurrentUser(User user) {
    _currentUser = user;
    notifyListeners();
  }

  // Classroom management
  Classroom createClassroom({required String name}) {
    if (_currentUser == null || _currentUser!.role != UserRole.teacher) {
      throw StateError('Only teachers can create classrooms');
    }
    final classroom = Classroom(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      code: _generateJoinCode(),
      teacherId: _currentUser!.id,
      createdAt: DateTime.now(),
    );
    _classrooms.add(classroom);
    // auto-enroll teacher for convenience
    _memberships.add(ClassroomMembership(
      classroomId: classroom.id,
      userId: _currentUser!.id,
      joinedAt: DateTime.now(),
    ));
    notifyListeners();
    return classroom;
  }

  void deleteClassroom(String classroomId) {
    _classrooms.removeWhere((c) => c.id == classroomId);
    _memberships.removeWhere((m) => m.classroomId == classroomId);
    _tasks.removeWhere((t) => t.classroomId == classroomId);
    notifyListeners();
  }

  List<Classroom> getClassroomsForCurrentUser() {
    if (_currentUser == null) return const [];
    if (_currentUser!.role == UserRole.teacher) {
      return _classrooms.where((c) => c.teacherId == _currentUser!.id).toList();
    } else {
      final joinedIds = _memberships
          .where((m) => m.userId == _currentUser!.id)
          .map((m) => m.classroomId)
          .toSet();
      return _classrooms.where((c) => joinedIds.contains(c.id)).toList();
    }
  }

  void joinClassroomByCode(String code) {
    if (_currentUser == null) throw StateError('No current user');
    final classroom = _classrooms.firstWhere((c) => c.code == code);
    final already = _memberships.any(
      (m) => m.classroomId == classroom.id && m.userId == _currentUser!.id,
    );
    if (!already) {
      _memberships.add(ClassroomMembership(
        classroomId: classroom.id,
        userId: _currentUser!.id,
        joinedAt: DateTime.now(),
      ));
      notifyListeners();
    }
  }

  List<User> getStudentsInClassroom(String classroomId) {
    final ids = _memberships
        .where((m) => m.classroomId == classroomId)
        .map((m) => m.userId)
        .toSet();
    return _users
        .where((u) => u.role == UserRole.student && ids.contains(u.id))
        .toList();
  }

  // Task management
  void addTask(Task task) {
    // For backward compatibility: allow tasks without classroomId.
    _tasks.add(task);
    notifyListeners();
  }

  // Preferred helper to add a task within a classroom and optionally target students
  void addClassroomTask({
    required String classroomId,
    required Task base,
    List<String> assignedStudentIds = const [],
  }) {
    _tasks.add(
      base.copyWith(
        classroomId: classroomId,
        assignedStudentIds: List.unmodifiable(assignedStudentIds),
      ),
    );
    notifyListeners();
  }

  void updateTask(Task updatedTask) {
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((task) => task.id == taskId);
    notifyListeners();
  }

  void toggleTaskStatus(String taskId) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      _tasks[index] = task.copyWith(
        status: task.status == TaskStatus.completed
            ? TaskStatus.pending
            : TaskStatus.completed,
      );
      notifyListeners();
    }
  }

  List<Task> getTasksByDate(
    DateTime date, {
    String? classroomId,
    String? forStudentId,
  }) {
    final Set<String>? joinedClassIds = forStudentId == null
        ? null
        : _memberships
            .where((m) => m.userId == forStudentId)
            .map((m) => m.classroomId)
            .toSet();

    return _tasks.where((task) {
      final dateMatch = task.dueDate.year == date.year &&
          task.dueDate.month == date.month &&
          task.dueDate.day == date.day;
      if (!dateMatch) return false;

      if (classroomId != null && task.classroomId != classroomId) return false;

      if (forStudentId != null) {
        // Students must only see tasks in their joined classrooms
        if (task.classroomId == null || !(joinedClassIds?.contains(task.classroomId) ?? false)) {
          return false;
        }
        // If task is targeted to specific students, ensure inclusion
        if (task.assignedStudentIds.isNotEmpty && !task.assignedStudentIds.contains(forStudentId)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  List<Task> getTasksBySubject(
    String subject, {
    String? classroomId,
    String? forStudentId,
  }) {
    final Set<String>? joinedClassIds = forStudentId == null
        ? null
        : _memberships
            .where((m) => m.userId == forStudentId)
            .map((m) => m.classroomId)
            .toSet();

    return _tasks.where((task) {
      if (task.subject != subject) return false;
      if (classroomId != null && task.classroomId != classroomId) return false;

      if (forStudentId != null) {
        if (task.classroomId == null || !(joinedClassIds?.contains(task.classroomId) ?? false)) {
          return false;
        }
        if (task.assignedStudentIds.isNotEmpty && !task.assignedStudentIds.contains(forStudentId)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  void addAnnouncement(Announcement announcement) {
    _announcements.add(announcement);
    notifyListeners();
  }

  String _generateJoinCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final now = DateTime.now().microsecondsSinceEpoch;
    final code = List.generate(6, (i) => chars[(now >> (i * 5)) % chars.length])
        .join();
    return code;
  }
}
