import 'package:material_ui/material_ui.dart';

class StudentClassItem {
  final String id;
  final String classId;
  final String subjectId;
  final String subjectName;
  final String subjectCode;
  final String teacherName;
  final String major;
  final String scheduleDay;
  final String scheduleTime;
  final String room;
  final int pendingTasksCount;
  final Color accentColor;
  final IconData icon;

  const StudentClassItem({
    required this.id,
    this.classId = '',
    this.subjectId = '',
    required this.subjectName,
    required this.subjectCode,
    required this.teacherName,
    required this.major,
    required this.scheduleDay,
    required this.scheduleTime,
    required this.room,
    this.pendingTasksCount = 0,
    required this.accentColor,
    required this.icon,
  });
}

class ClassPollOption {
  final String id;
  final String text;
  final int votes;

  const ClassPollOption({
    required this.id,
    required this.text,
    required this.votes,
  });
}

class ClassAttachment {
  final String type; // 'pdf' | 'ppt' | 'link' | 'image'
  final String name;
  final String sizeOrUrl;

  const ClassAttachment({
    required this.type,
    required this.name,
    required this.sizeOrUrl,
  });
}

class ClassCommentItem {
  final String authorName;
  final String date;
  final String content;

  const ClassCommentItem({
    required this.authorName,
    required this.date,
    required this.content,
  });
}

class ClassAnnouncementItem {
  final String id;
  final String? pollId;
  final String authorName;
  final String date;
  final String content;
  final List<ClassAttachment> attachments;
  final String? pollQuestion;
  final List<ClassPollOption> pollOptions;
  final String? userVotedOptionId;
  final List<ClassCommentItem> comments;

  const ClassAnnouncementItem({
    required this.id,
    this.pollId,
    required this.authorName,
    required this.date,
    required this.content,
    this.attachments = const [],
    this.pollQuestion,
    this.pollOptions = const [],
    this.userVotedOptionId,
    this.comments = const [],
  });
}

class ClassMaterialItem {
  final String id;
  final String topic;
  final String title;
  final String description;
  final String authorName;
  final String date;
  final List<ClassAttachment> attachments;

  const ClassMaterialItem({
    required this.id,
    required this.topic,
    required this.title,
    required this.description,
    required this.authorName,
    required this.date,
    this.attachments = const [],
  });
}

class ClassAssignmentItem {
  final String id;
  final String title;
  final String typeLabel; // LATIHAN, QUIZ, UTS, UAS
  final String questionTypeLabel; // Pilihan Ganda, Essay, Campuran
  final String status; // 'active' | 'submitted' | 'graded'
  final String deadlineText;
  final DateTime? deadlineAt;
  final int durationMinutes;
  final int totalQuestions;
  final int? score;

  const ClassAssignmentItem({
    required this.id,
    required this.title,
    required this.typeLabel,
    required this.questionTypeLabel,
    required this.status,
    required this.deadlineText,
    this.deadlineAt,
    required this.durationMinutes,
    required this.totalQuestions,
    this.score,
  });
}

class ClassMeetingAttendanceItem {
  final int meetingNumber;
  final String title;
  final String dateText;
  final String timeText;
  final String status; // 'H' | 'I' | 'S' | 'A'

  const ClassMeetingAttendanceItem({
    required this.meetingNumber,
    required this.title,
    required this.dateText,
    required this.timeText,
    required this.status,
  });
}

class ClassAssignmentOption {
  final String key;
  final String text;

  const ClassAssignmentOption({required this.key, required this.text});
}

class ClassAssignmentQuestion {
  final String id;
  final String type; // MULTIPLE_CHOICE | ESSAY | TRUE_FALSE | SHORT_ANSWER
  final String text;
  final List<ClassAssignmentOption> options;
  final int points;

  const ClassAssignmentQuestion({
    required this.id,
    required this.type,
    required this.text,
    this.options = const <ClassAssignmentOption>[],
    this.points = 10,
  });
}
