
class Classroom {
  final String id;
  final String name;
  final String code; // join code
  final String teacherId;
  final DateTime createdAt;

  Classroom({
    required this.id,
    required this.name,
    required this.code,
    required this.teacherId,
    required this.createdAt,
  });
}

class ClassroomMembership {
  final String classroomId;
  final String userId;
  final DateTime joinedAt;

  ClassroomMembership({
    required this.classroomId,
    required this.userId,
    required this.joinedAt,
  });
}

class AssignedTaskTarget {
  final String taskId;
  final String classroomId;
  final List<String> studentIds; // if empty, assigned to whole class

  AssignedTaskTarget({
    required this.taskId,
    required this.classroomId,
    required this.studentIds,
  });
}
