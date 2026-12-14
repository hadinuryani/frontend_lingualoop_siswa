import '../features/classes/models/class_models.dart';
import '../features/grades/models/grade_models.dart';
import '../features/home/models/home_models.dart';
import '../features/home/widgets/home_recent_announcements_section.dart';
import '../features/home/widgets/home_upcoming_tasks_section.dart';
import '../features/schedule/models/schedule_models.dart';

class StudentDashboardData {
  final String studentName;
  final String className;
  final String academicYear;
  final String semester;
  final DateTime? serverTime;
  final int totalSubjects;
  final int pendingTasks;
  final int attendanceRate;
  final List<HomeScheduleItem> todaySchedule;
  final List<HomeTaskItem> upcomingTasks;
  final List<HomeAnnouncementItem> recentAnnouncements;

  const StudentDashboardData({
    required this.studentName,
    required this.className,
    this.academicYear = '',
    this.semester = '',
    this.serverTime,
    required this.totalSubjects,
    required this.pendingTasks,
    required this.attendanceRate,
    required this.todaySchedule,
    required this.upcomingTasks,
    required this.recentAnnouncements,
  });
}

class StudentScheduleData {
  final String className;
  final String academicYear;
  final String semester;
  final String todayDay;
  final DateTime? serverTime;
  final Map<String, List<ScheduleSlot>> weeklySchedule;

  const StudentScheduleData({
    required this.className,
    required this.academicYear,
    this.semester = '',
    this.todayDay = '',
    this.serverTime,
    required this.weeklySchedule,
  });
}

class StudentClassesData {
  final String className;
  final String majorName;
  final List<StudentClassItem> items;

  const StudentClassesData({
    required this.className,
    required this.majorName,
    required this.items,
  });
}

class StudentGradesData {
  final String academicYear;
  final String semester;
  final int kkm;
  final double overallAverage;
  final String predicate;
  final int passedCount;
  final double tugasOverall;
  final double utsOverall;
  final List<SubjectGradeSummary> subjects;

  const StudentGradesData({
    required this.academicYear,
    required this.semester,
    required this.kkm,
    required this.overallAverage,
    required this.predicate,
    required this.passedCount,
    required this.tugasOverall,
    required this.utsOverall,
    required this.subjects,
  });

  static const StudentGradesData empty = StudentGradesData(
    academicYear: '-',
    semester: '-',
    kkm: 75,
    overallAverage: 0,
    predicate: '-',
    passedCount: 0,
    tugasOverall: 0,
    utsOverall: 0,
    subjects: <SubjectGradeSummary>[],
  );
}

class ReportCardSubjectData {
  final String subjectCode;
  final String subjectName;
  final int kkm;
  final double finalScore;
  final String predicate;
  final bool isPassing;
  final String description;

  const ReportCardSubjectData({
    required this.subjectCode,
    required this.subjectName,
    required this.kkm,
    required this.finalScore,
    required this.predicate,
    required this.isPassing,
    required this.description,
  });
}

class StudentReportCardData {
  final String studentName;
  final String nis;
  final String className;
  final String majorName;
  final String academicYear;
  final String semester;
  final String homeroomTeacher;
  final String homeroomNote;
  final double overallAverage;
  final String overallGrade;
  final int hadirCount;
  final int izinCount;
  final int sakitCount;
  final int alphaCount;
  final List<ReportCardSubjectData> subjects;

  const StudentReportCardData({
    required this.studentName,
    required this.nis,
    required this.className,
    required this.majorName,
    required this.academicYear,
    required this.semester,
    required this.homeroomTeacher,
    required this.homeroomNote,
    required this.overallAverage,
    required this.overallGrade,
    required this.hadirCount,
    required this.izinCount,
    required this.sakitCount,
    required this.alphaCount,
    required this.subjects,
  });
}

class StudentProfileData {
  final String id;
  final String fullName;
  final String nis;
  final String username;
  final String email;
  final String gender;
  final String birthPlace;
  final String birthDate;
  final String className;
  final String majorName;
  final String academicYear;
  final String semester;
  final String homeroomTeacher;
  final String phone;
  final String addressRegion;
  final String addressDetail;
  final String? photo;

  const StudentProfileData({
    required this.id,
    required this.fullName,
    required this.nis,
    required this.username,
    required this.email,
    this.gender = '',
    this.birthPlace = '',
    this.birthDate = '',
    required this.className,
    required this.majorName,
    this.academicYear = '',
    this.semester = '',
    this.homeroomTeacher = '',
    required this.phone,
    required this.addressRegion,
    required this.addressDetail,
    this.photo,
  });
}

class StudentSubmissionReview {
  final String id;
  final String status;
  final String submittedFileUrl;
  final String submittedFileName;
  final double? totalScore;
  final int maxScore;
  final String teacherNotes;
  final Map<String, String> selectedOptions;
  final Map<String, String> essayAnswers;
  final Map<String, String> questionFeedbacks;

  const StudentSubmissionReview({
    required this.id,
    this.status = 'SUBMITTED',
    this.submittedFileUrl = '',
    this.submittedFileName = '',
    this.totalScore,
    this.maxScore = 100,
    this.teacherNotes = '',
    this.selectedOptions = const <String, String>{},
    this.essayAnswers = const <String, String>{},
    this.questionFeedbacks = const <String, String>{},
  });
}
