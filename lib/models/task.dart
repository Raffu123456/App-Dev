import 'package:flutter/material.dart';

enum TaskPriority { low, medium, high }
enum TaskStatus { pending, completed, overdue }

class Task {
  final String id;
  final String title;
  final String description;
  final String subject;
  final DateTime dueDate;
  final TaskPriority priority;
  final Color subjectColor;
  final String? classroomId; // the classroom this task belongs to
  final List<String> assignedStudentIds; // empty => entire class
  final bool isRecurring;
  final String? recurringPattern;
  TaskStatus status;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.dueDate,
    required this.priority,
    required this.subjectColor,
    this.classroomId,
    this.assignedStudentIds = const [],
    this.isRecurring = false,
    this.recurringPattern,
    this.status = TaskStatus.pending,
    required this.createdAt,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? subject,
    DateTime? dueDate,
    TaskPriority? priority,
    Color? subjectColor,
    String? classroomId,
    List<String>? assignedStudentIds,
    bool? isRecurring,
    String? recurringPattern,
    TaskStatus? status,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      subjectColor: subjectColor ?? this.subjectColor,
      classroomId: classroomId ?? this.classroomId,
      assignedStudentIds: assignedStudentIds ?? this.assignedStudentIds,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringPattern: recurringPattern ?? this.recurringPattern,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class Subject {
  final String name;
  final Color color;
  final String teacher;

  Subject({
    required this.name,
    required this.color,
    required this.teacher,
  });
}

class Announcement {
  final String id;
  final String title;
  final String content;
  final String teacher;
  final String subject;
  final DateTime createdAt;
  final bool isUrgent;

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.teacher,
    required this.subject,
    required this.createdAt,
    this.isUrgent = false,
  });
}