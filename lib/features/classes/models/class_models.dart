import 'package:material_ui/material_ui.dart';

class StudentClassItem {
  final String id;
  final String classId;
  final String subjectId;
  final String subjectName;
  final String subjectCode;
  final String teacherName;
  final String teacherPhoto;
  final String teacherEmail;
  final String teacherPhone;
  final String teacherNip;
  final String homeroomTeacher;
  final String major;
  final String scheduleDay;
  final String scheduleTime;
  final String room;
  final int pendingTasksCount;
  final double? averageScore;
  final int kkm;
  final Color accentColor;
  final IconData icon;

  const StudentClassItem({
    required this.id,
    this.classId = '',
    this.subjectId = '',
    required this.subjectName,
    required this.subjectCode,
    required this.teacherName,
    this.teacherPhoto = '',
    this.teacherEmail = '',
    this.teacherPhone = '',
    this.teacherNip = '',
    this.homeroomTeacher = '',
    required this.major,
    required this.scheduleDay,
    required this.scheduleTime,
    required this.room,
    this.pendingTasksCount = 0,
    this.averageScore,
    this.kkm = 75,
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
  final String url;

  const ClassAttachment({
    required this.type,
    required this.name,
    required this.sizeOrUrl,
    this.url = '',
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
  final String imageUrl;
  final List<ClassAssignmentOption> options;
  final int points;

  const ClassAssignmentQuestion({
    required this.id,
    required this.type,
    required this.text,
    this.imageUrl = '',
    this.options = const <ClassAssignmentOption>[],
    this.points = 10,
  });
}

class ClassAssignmentDetail {
  final String id;
  final String title;
  final String description;
  final String submissionType; // FILE | QUIZ | BOTH
  final String deadlineText;
  final String attachmentUrl;
  final String attachmentName;
  final int maxScore;
  final int passingScore;
  final List<ClassAssignmentQuestion> questions;

  const ClassAssignmentDetail({
    required this.id,
    required this.title,
    this.description = '',
    this.submissionType = 'FILE',
    this.deadlineText = '',
    this.attachmentUrl = '',
    this.attachmentName = '',
    this.maxScore = 100,
    this.passingScore = 75,
    this.questions = const <ClassAssignmentQuestion>[],
  });
}

class ClassMemberItem {
  final String id;
  final String fullName;
  final String nis;
  final String nip;
  final String email;
  final String phone;
  final String roleLabel;
  final String? photo;
  final bool isMe;

  const ClassMemberItem({
    required this.id,
    required this.fullName,
    this.nis = '',
    this.nip = '',
    this.email = '',
    this.phone = '',
    this.roleLabel = 'Siswa',
    this.photo,
    this.isMe = false,
  });
}

class ClassMembersData {
  final List<ClassMemberItem> teachers;
  final List<ClassMemberItem> students;

  const ClassMembersData({
    required this.teachers,
    required this.students,
  });
}

/// Argumen navigasi opsional ke [ClassDetailScreen] untuk membuka tab awal tertentu.
class ClassDetailRouteArgs {
  final StudentClassItem classItem;
  final int initialTabIndex;

  const ClassDetailRouteArgs({
    required this.classItem,
    this.initialTabIndex = 0,
  });
}
