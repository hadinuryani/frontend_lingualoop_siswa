import 'package:material_ui/material_ui.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/state/app_session_store.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/json_helpers.dart';
import '../features/classes/models/class_models.dart';
import '../features/grades/models/grade_models.dart';
import '../features/home/widgets/home_recent_announcements_section.dart';
import '../features/home/widgets/home_today_schedule_card.dart';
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

/// Service portal siswa untuk konsum API backend LinguaLoop.
class StudentPortalService {
  final ApiClient _client;

  StudentPortalService({ApiClient? client})
      : _client = client ?? ApiClient.instance;

  Future<StudentDashboardData> fetchDashboard() async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.studentDashboard);
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    final Map<String, dynamic> stats = JsonHelpers.asMap(data['stats']);

    final List<HomeScheduleItem> today =
        JsonHelpers.asList(data['todaySchedule']).map((Map<String, dynamic> m) {
      return HomeScheduleItem(
        timeRange: JsonHelpers.str(m['timeRange']),
        subject: JsonHelpers.str(m['subject']),
        roomAndTeacher:
            '${JsonHelpers.str(m['room'])} • ${JsonHelpers.str(m['teacherName'])}',
        isOngoing: m['isOngoing'] == true,
      );
    }).toList();

    final String rawServerTime = JsonHelpers.str(data['serverTime']);
    final String academicYear = JsonHelpers.str(data['academicYear']);
    final String semester = JsonHelpers.str(data['semester']);
    AppSessionStore.instance.syncServerTime(rawServerTime);
    AppSessionStore.instance.updateAcademicContext(
      academicYear: academicYear,
      semester: semester,
    );

    final List<HomeTaskItem> tasks =
        JsonHelpers.asList(data['upcomingTasks']).map((Map<String, dynamic> m) {
      final String rawDeadlineAt = JsonHelpers.str(m['deadlineAt']);
      return HomeTaskItem(
        id: JsonHelpers.str(m['id']),
        classId: JsonHelpers.str(m['classId']),
        subjectId: JsonHelpers.str(m['subjectId']),
        title: JsonHelpers.str(m['title']),
        subject: JsonHelpers.str(m['subject']),
        typeLabel: JsonHelpers.str(m['typeLabel']),
        submissionType: JsonHelpers.str(m['submissionType'], fallback: 'FILE'),
        questionsCount: JsonHelpers.integer(m['questionsCount']),
        deadlineText: JsonHelpers.str(m['deadlineText']),
        deadlineAt: rawDeadlineAt.isEmpty
            ? null
            : DateTime.tryParse(rawDeadlineAt),
        isUrgent: m['isUrgent'] == true,
      );
    }).toList();

    final List<HomeAnnouncementItem> anns =
        JsonHelpers.asList(data['recentAnnouncements'])
            .map((Map<String, dynamic> m) {
      return HomeAnnouncementItem(
        id: JsonHelpers.str(m['id']),
        classId: JsonHelpers.str(m['classId']),
        subjectId: JsonHelpers.str(m['subjectId']),
        subjectClassId: JsonHelpers.str(m['subjectClassId']),
        teacherName: JsonHelpers.str(m['teacherName']),
        subjectName: JsonHelpers.str(m['subjectName']),
        dateLabel: JsonHelpers.str(m['dateLabel']),
        content: JsonHelpers.str(m['content']),
      );
    }).toList();

    return StudentDashboardData(
      studentName: JsonHelpers.str(
        data['studentName'],
        fallback: 'Siswa',
      ),
      className: JsonHelpers.str(data['className'], fallback: '-'),
      academicYear: academicYear,
      semester: semester,
      serverTime: rawServerTime.isEmpty
          ? null
          : DateTime.tryParse(rawServerTime)?.toLocal(),
      totalSubjects: JsonHelpers.integer(stats['totalSubjects']),
      pendingTasks: JsonHelpers.integer(stats['pendingTasks']),
      attendanceRate:
          JsonHelpers.integer(stats['attendanceRate'], fallback: 100),
      todaySchedule: today,
      upcomingTasks: tasks,
      recentAnnouncements: anns,
    );
  }

  Future<StudentScheduleData> fetchSchedules() async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.studentSchedules);
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    final Map<String, dynamic> rawWeekly =
        JsonHelpers.asMap(data['weeklySchedule']);

    final String rawServerTime = JsonHelpers.str(data['serverTime']);
    final String academicYear = JsonHelpers.str(data['academicYear'], fallback: '-');
    final String semester = JsonHelpers.str(data['semester']);
    AppSessionStore.instance.syncServerTime(rawServerTime);
    AppSessionStore.instance.updateAcademicContext(
      academicYear: academicYear,
      semester: semester,
    );

    final Map<String, List<ScheduleSlot>> weekly =
        <String, List<ScheduleSlot>>{};
    rawWeekly.forEach((String day, Object? listObj) {
      weekly[day] = JsonHelpers.asList(listObj).map((Map<String, dynamic> m) {
        return ScheduleSlot(
          period: JsonHelpers.integer(m['period'], fallback: 1),
          timeRange: JsonHelpers.str(m['timeRange']),
          subject: JsonHelpers.str(m['subject']),
          teacherName: JsonHelpers.str(m['teacherName']),
          room: JsonHelpers.str(m['room']),
          isOngoing: m['isOngoing'] == true,
        );
      }).toList();
    });

    return StudentScheduleData(
      className: JsonHelpers.str(data['className'], fallback: '-'),
      academicYear: academicYear,
      semester: semester,
      todayDay: JsonHelpers.str(data['todayDay']),
      serverTime: rawServerTime.isEmpty
          ? null
          : DateTime.tryParse(rawServerTime)?.toLocal(),
      weeklySchedule: weekly,
    );
  }

  Future<StudentClassesData> fetchClasses() async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.studentClasses);
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    final String majorName = JsonHelpers.str(data['majorName'], fallback: 'Umum');
    final List<StudentClassItem> items =
        JsonHelpers.asList(data['items']).asMap().entries.map((entry) {
      final int idx = entry.key;
      final Map<String, dynamic> m = entry.value;
      return _mapSubjectClass(m, idx: idx, majorName: majorName);
    }).toList();

    return StudentClassesData(
      className: JsonHelpers.str(data['className'], fallback: '-'),
      majorName: majorName,
      items: items,
    );
  }

  Future<StudentClassItem> fetchClassDetail(String subjectClassId) async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.studentClassDetail(subjectClassId));
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    return _mapSubjectClass(data);
  }

  StudentClassItem _mapSubjectClass(
    Map<String, dynamic> m, {
    int idx = 0,
    String majorName = 'Umum',
  }) {
    final String subjectName = JsonHelpers.str(m['subjectName']);
    return StudentClassItem(
      id: JsonHelpers.str(m['id']),
      classId: JsonHelpers.str(m['classId']),
      subjectId: JsonHelpers.str(m['subjectId']),
      subjectName: subjectName,
      subjectCode: JsonHelpers.str(m['code']),
      teacherName: JsonHelpers.str(m['teacherName']),
      teacherPhoto: JsonHelpers.str(m['teacherPhoto']),
      teacherEmail: JsonHelpers.str(m['teacherEmail']),
      teacherPhone: JsonHelpers.str(m['teacherPhone']),
      teacherNip: JsonHelpers.str(m['teacherNip']),
      homeroomTeacher: JsonHelpers.str(m['homeroomTeacher']),
      major: JsonHelpers.str(m['majorName'], fallback: majorName),
      scheduleDay: JsonHelpers.str(m['scheduleDay'], fallback: '-'),
      scheduleTime: JsonHelpers.str(m['scheduleTime'], fallback: '-'),
      room: JsonHelpers.str(m['room'], fallback: '-'),
      pendingTasksCount: JsonHelpers.integer(m['activeTasksCount']),
      accentColor: AppColors.primaryStrong,
      icon: _subjectIcon(idx, subjectName),
    );
  }

  Future<List<ClassAnnouncementItem>> fetchClassAnnouncements(
    String classId,
  ) async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.classAnnouncements(classId));
    final List<Map<String, dynamic>> rawList =
        JsonHelpers.extractDataList(res['data']);

    final List<ClassAnnouncementItem> result = <ClassAnnouncementItem>[];
    for (final Map<String, dynamic> m in rawList) {
      final Map<String, dynamic> author = JsonHelpers.asMap(m['author']);
      final Map<String, dynamic> poll = JsonHelpers.asMap(m['poll']);
      final String id = JsonHelpers.str(m['id']);

      final List<ClassAttachment> atts =
          JsonHelpers.asList(m['attachments']).map((Map<String, dynamic> a) {
        return ClassAttachment(
          type: JsonHelpers.str(a['type'], fallback: 'pdf'),
          name: JsonHelpers.str(a['name']),
          sizeOrUrl:
              JsonHelpers.str(a['size'], fallback: JsonHelpers.str(a['url'])),
        );
      }).toList();

      final List<ClassPollOption> opts =
          JsonHelpers.asList(poll['options']).map((Map<String, dynamic> o) {
        return ClassPollOption(
          id: JsonHelpers.str(o['id']),
          text: JsonHelpers.str(o['text']),
          votes: JsonHelpers.integer(o['votes']),
        );
      }).toList();

      List<ClassCommentItem> comments = <ClassCommentItem>[];
      if (JsonHelpers.integer(m['commentsCount']) > 0) {
        comments = await fetchAnnouncementComments(id);
      }

      result.add(
        ClassAnnouncementItem(
          id: id,
          pollId: poll.isNotEmpty ? JsonHelpers.str(poll['id']) : null,
          authorName: JsonHelpers.str(author['name'], fallback: 'Guru Mapel'),
          date: JsonHelpers.str(m['date']),
          content: JsonHelpers.str(m['content']),
          attachments: atts,
          pollQuestion:
              poll.isNotEmpty ? JsonHelpers.str(poll['question']) : null,
          pollOptions: opts,
          userVotedOptionId: poll['userVotedOptionId']?.toString(),
          comments: comments,
        ),
      );
    }
    return result;
  }

  Future<List<ClassCommentItem>> fetchAnnouncementComments(
    String announcementId,
  ) async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.announcementComments(announcementId));
    return JsonHelpers.extractDataList(res['data'])
        .map((Map<String, dynamic> c) {
      final Map<String, dynamic> author = JsonHelpers.asMap(c['author']);
      return ClassCommentItem(
        authorName: JsonHelpers.str(author['name'], fallback: 'Pengguna'),
        date: JsonHelpers.str(c['date']),
        content: JsonHelpers.str(c['content']),
      );
    }).toList();
  }

  Future<void> votePoll({
    required String pollId,
    required String optionId,
  }) async {
    await _client.post(
      ApiConstants.votePoll(pollId),
      body: <String, dynamic>{'optionId': optionId},
    );
  }

  Future<void> postAnnouncementComment({
    required String announcementId,
    required String content,
  }) async {
    await _client.post(
      ApiConstants.announcementComments(announcementId),
      body: <String, dynamic>{'content': content},
    );
  }

  Future<List<ClassMaterialItem>> fetchClassMaterials(String classId) async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.classMaterials(classId));
    return JsonHelpers.extractDataList(res['data'])
        .map((Map<String, dynamic> m) {
      final Map<String, dynamic> author = JsonHelpers.asMap(m['author']);
      final List<ClassAttachment> atts =
          JsonHelpers.asList(m['attachments']).map((Map<String, dynamic> a) {
        return ClassAttachment(
          type: JsonHelpers.str(a['type'], fallback: 'pdf'),
          name: JsonHelpers.str(a['name']),
          sizeOrUrl:
              JsonHelpers.str(a['size'], fallback: JsonHelpers.str(a['url'])),
        );
      }).toList();

      return ClassMaterialItem(
        id: JsonHelpers.str(m['id']),
        topic: JsonHelpers.str(m['topic'], fallback: 'Materi Kelas'),
        title: JsonHelpers.str(m['title']),
        description: JsonHelpers.str(m['description']),
        authorName: JsonHelpers.str(author['name'], fallback: 'Guru Mapel'),
        date: JsonHelpers.str(m['date']),
        attachments: atts,
      );
    }).toList();
  }

  Future<List<ClassAssignmentItem>> fetchClassAssignments(
    String classId,
  ) async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.classAssignments(classId));
    return JsonHelpers.extractDataList(res['data'])
        .map((Map<String, dynamic> m) {
      final String status = _mapAssignmentStatus(JsonHelpers.str(m['status']));
      final String subType =
          JsonHelpers.str(m['submissionType'], fallback: 'FILE');
      final String rawDeadlineAt = JsonHelpers.str(m['deadlineAt']);
      return ClassAssignmentItem(
        id: JsonHelpers.str(m['id']),
        title: JsonHelpers.str(m['title']),
        typeLabel: JsonHelpers.str(m['type'], fallback: 'TUGAS'),
        questionTypeLabel: subType == 'QUIZ'
            ? 'Pilihan Ganda'
            : (subType == 'BOTH' ? 'Essay & Upload' : 'Upload File'),
        status: status,
        deadlineText:
            JsonHelpers.str(m['deadlineStr'], fallback: 'Tanpa Tenggat'),
        deadlineAt: rawDeadlineAt.isEmpty
            ? null
            : DateTime.tryParse(rawDeadlineAt),
        durationMinutes: JsonHelpers.integer(m['durationMinutes']),
        totalQuestions: JsonHelpers.integer(m['questionsCount']),
        score: JsonHelpers.nullableDecimal(m['score'])?.round(),
      );
    }).toList();
  }

  Future<ClassAssignmentDetail> fetchAssignmentDetail(
    String assignmentId,
  ) async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.assignmentDetail(assignmentId));
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    final List<ClassAssignmentQuestion> questions =
        JsonHelpers.asList(data['questions']).map((Map<String, dynamic> q) {
      final List<ClassAssignmentOption> opts =
          JsonHelpers.asList(q['options']).map((Map<String, dynamic> o) {
        return ClassAssignmentOption(
          key: JsonHelpers.str(o['key']),
          text: JsonHelpers.str(o['text']),
        );
      }).toList();
      return ClassAssignmentQuestion(
        id: JsonHelpers.str(q['id']),
        type: JsonHelpers.str(q['type'], fallback: 'MULTIPLE_CHOICE'),
        text: JsonHelpers.str(q['text']),
        imageUrl: JsonHelpers.str(q['image']),
        options: opts,
        points: JsonHelpers.integer(q['points'], fallback: 10),
      );
    }).toList();

    return ClassAssignmentDetail(
      id: JsonHelpers.str(data['id'], fallback: assignmentId),
      title: JsonHelpers.str(data['title']),
      description: JsonHelpers.str(data['description']),
      submissionType: JsonHelpers.str(data['submissionType'], fallback: 'FILE'),
      deadlineText: JsonHelpers.str(data['deadlineStr'], fallback: 'Tanpa Tenggat'),
      attachmentUrl: JsonHelpers.str(data['attachmentUrl']),
      attachmentName: JsonHelpers.str(data['attachmentName']),
      maxScore: JsonHelpers.integer(data['maxScore'], fallback: 100),
      passingScore: JsonHelpers.integer(data['passingScore'], fallback: 75),
      questions: questions,
    );
  }

  Future<List<ClassAssignmentQuestion>> fetchAssignmentQuestions(
    String assignmentId,
  ) async {
    final ClassAssignmentDetail detail =
        await fetchAssignmentDetail(assignmentId);
    return detail.questions;
  }

  Future<StudentSubmissionReview?> fetchMyAssignmentSubmission(
    String assignmentId, {
    String? myStudentId,
  }) async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.assignmentSubmissions(assignmentId));
    final List<Map<String, dynamic>> rows =
        JsonHelpers.extractDataList(res['data']);
    if (rows.isEmpty) return null;

    Map<String, dynamic>? mine;
    for (final Map<String, dynamic> r in rows) {
      final String sid = JsonHelpers.str(r['studentId']);
      if (myStudentId != null && myStudentId.isNotEmpty && sid == myStudentId) {
        mine = r;
        break;
      }
    }
    mine ??= rows.first;

    final Map<String, String> selected = <String, String>{};
    final Map<String, String> essays = <String, String>{};
    final Map<String, String> feedbacks = <String, String>{};

    for (final Map<String, dynamic> a in JsonHelpers.asList(mine['answers'])) {
      final String qid = JsonHelpers.str(a['questionId']);
      if (qid.isEmpty) continue;
      final String opt = JsonHelpers.str(a['selectedOption']);
      final String txt = JsonHelpers.str(a['studentAnswerText']);
      final String fb = JsonHelpers.str(a['teacherFeedback']);
      if (opt.isNotEmpty) selected[qid] = opt;
      if (txt.isNotEmpty) essays[qid] = txt;
      if (fb.isNotEmpty) feedbacks[qid] = fb;
    }

    return StudentSubmissionReview(
      id: JsonHelpers.str(mine['id']),
      status: JsonHelpers.str(mine['status'], fallback: 'SUBMITTED'),
      submittedFileUrl: JsonHelpers.str(mine['submittedFileUrl']),
      submittedFileName: JsonHelpers.str(mine['submittedFileName']),
      totalScore: JsonHelpers.nullableDecimal(mine['totalScore']),
      maxScore: JsonHelpers.integer(mine['maxScore'], fallback: 100),
      teacherNotes: JsonHelpers.str(mine['teacherNotes']),
      selectedOptions: selected,
      essayAnswers: essays,
      questionFeedbacks: feedbacks,
    );
  }

  Future<Map<String, String>> uploadFile({
    required String filePath,
    String resourceType = 'submissions',
  }) async {
    final Map<String, dynamic> res = await _client.uploadMultipart(
      ApiConstants.uploadFile,
      filePath: filePath,
      resourceType: resourceType,
    );
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    return <String, String>{
      'url': JsonHelpers.str(data['url']),
      'name': JsonHelpers.str(
        data['original_name'],
        fallback: JsonHelpers.str(data['originalName']),
      ),
    };
  }

  Future<void> submitAssignment({
    required String assignmentId,
    String submittedFileUrl = '',
    String submittedFileName = '',
    List<Map<String, dynamic>> answers = const <Map<String, dynamic>>[],
  }) async {
    await _client.post(
      ApiConstants.submitAssignment(assignmentId),
      body: <String, dynamic>{
        'submittedFileUrl': submittedFileUrl,
        'submittedFileName': submittedFileName,
        'answers': answers,
      },
    );
  }

  Future<ClassMembersData> fetchClassMembers({
    required String classId,
    String? subjectClassId,
    String? subjectId,
    required String teacherName,
    String? teacherPhoto,
    String? teacherEmail,
    String? teacherPhone,
    String? teacherNip,
    String? homeroomTeacher,
    String? myStudentId,
    String? myFullName,
    String? myNis,
    String? myPhoto,
  }) async {
    final String memberLookupId = (subjectClassId != null &&
            subjectClassId.isNotEmpty)
        ? subjectClassId
        : (subjectId != null && subjectId.isNotEmpty ? subjectId : '');
    if (memberLookupId.isNotEmpty) {
      try {
        final Map<String, dynamic> res = await _client.get(
          ApiConstants.studentClassMembers(memberLookupId),
        );
        final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
        final List<ClassMemberItem> apiTeachers =
            JsonHelpers.asList(data['teachers']).map((Map<String, dynamic> t) {
          return ClassMemberItem(
            id: JsonHelpers.str(t['id']),
            fullName: JsonHelpers.str(t['fullName'], fallback: 'Guru Pengampu'),
            nip: JsonHelpers.str(t['nip']),
            email: JsonHelpers.str(t['email']),
            phone: JsonHelpers.str(t['phone']),
            roleLabel: JsonHelpers.str(t['roleLabel'], fallback: 'Guru Pengampu'),
            photo: t['photo']?.toString(),
          );
        }).toList();

        final List<ClassMemberItem> apiStudents =
            JsonHelpers.asList(data['students']).map((Map<String, dynamic> s) {
          final String sid = JsonHelpers.str(s['id']);
          return ClassMemberItem(
            id: sid,
            fullName: JsonHelpers.str(s['fullName'], fallback: 'Siswa'),
            nis: JsonHelpers.str(s['nis']),
            roleLabel: JsonHelpers.str(s['roleLabel'], fallback: 'Siswa'),
            photo: s['photo']?.toString(),
            isMe: s['isMe'] == true ||
                (myStudentId != null &&
                    myStudentId.isNotEmpty &&
                    sid == myStudentId),
          );
        }).toList();

        if (apiTeachers.isNotEmpty || apiStudents.isNotEmpty) {
          return ClassMembersData(teachers: apiTeachers, students: apiStudents);
        }
      } catch (_) {
        // Fallback jika backend belum menyediakan endpoint members.
      }
    }

    final List<ClassMemberItem> teachers = <ClassMemberItem>[
      ClassMemberItem(
        id: 'teacher-main',
        fullName: teacherName.isNotEmpty ? teacherName : 'Guru Pengampu',
        nip: teacherNip ?? '',
        email: teacherEmail ?? '',
        phone: teacherPhone ?? '',
        photo: teacherPhoto,
        roleLabel: 'Guru Pengampu',
      ),
      if (homeroomTeacher != null &&
          homeroomTeacher.trim().isNotEmpty &&
          homeroomTeacher.trim() != '-' &&
          homeroomTeacher.trim() != teacherName.trim())
        ClassMemberItem(
          id: 'teacher-homeroom',
          fullName: homeroomTeacher.trim(),
          roleLabel: 'Wali Kelas',
        ),
    ];

    final List<ClassMemberItem> students = <ClassMemberItem>[];
    try {
      final Map<String, dynamic> res = await _client.get(
        ApiConstants.classGradebook(classId, subjectId: subjectId),
      );
      final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
      for (final Map<String, dynamic> s
          in JsonHelpers.asList(data['students'])) {
        final String sid = JsonHelpers.str(
          s['studentId'],
          fallback: JsonHelpers.str(s['id']),
        );
        final bool isMe = myStudentId != null &&
            myStudentId.isNotEmpty &&
            sid == myStudentId;
        students.add(
          ClassMemberItem(
            id: sid,
            fullName: JsonHelpers.str(
              s['studentName'],
              fallback: JsonHelpers.str(s['name'], fallback: 'Siswa'),
            ),
            nis: JsonHelpers.str(
              s['nisn'],
              fallback: JsonHelpers.str(s['nis']),
            ),
            photo: s['photo']?.toString(),
            isMe: isMe,
          ),
        );
      }
    } catch (_) {
      // Fallback ke siswa aktif jika gradebook belum tersedia.
    }

    if (myStudentId != null &&
        myStudentId.isNotEmpty &&
        !students.any((ClassMemberItem s) => s.id == myStudentId)) {
      students.add(
        ClassMemberItem(
          id: myStudentId,
          fullName: myFullName ?? 'Siswa',
          nis: myNis ?? '',
          photo: myPhoto,
          isMe: true,
        ),
      );
    }

    students.sort(
      (ClassMemberItem a, ClassMemberItem b) =>
          a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
    );

    return ClassMembersData(teachers: teachers, students: students);
  }

  Future<StudentGradesData> fetchGrades() async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.studentGrades);
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);

    final List<SubjectGradeSummary> subjects =
        JsonHelpers.asList(data['subjects']).asMap().entries.map((entry) {
      final int idx = entry.key;
      final Map<String, dynamic> m = entry.value;
      final List<GradeAssessmentItem> items =
          JsonHelpers.asList(m['assessments']).map((Map<String, dynamic> a) {
        return GradeAssessmentItem(
          id: JsonHelpers.str(a['id']),
          title: JsonHelpers.str(a['title']),
          category: JsonHelpers.str(a['category']),
          date: JsonHelpers.str(a['date'], fallback: '-'),
          score: JsonHelpers.decimal(a['score']),
          maxScore: JsonHelpers.decimal(a['maxScore'], fallback: 100),
          teacherNote: a['teacherNote']?.toString().isNotEmpty == true
              ? a['teacherNote'].toString()
              : null,
        );
      }).toList();

      return SubjectGradeSummary(
        subjectId: JsonHelpers.str(m['subjectId']),
        subjectName: JsonHelpers.str(m['subjectName']),
        subjectCode: JsonHelpers.str(m['subjectCode']),
        teacherName: JsonHelpers.str(m['teacherName']),
        kkm: JsonHelpers.integer(m['kkm'], fallback: 75),
        averageScore: JsonHelpers.decimal(m['averageScore']),
        tugasAvg: JsonHelpers.decimal(m['tugasAvg']),
        kuisAvg: JsonHelpers.decimal(m['kuisAvg']),
        utsScore: JsonHelpers.nullableDecimal(m['utsScore']),
        uasScore: JsonHelpers.nullableDecimal(m['uasScore']),
        accentColor: AppColors.primaryStrong,
        icon: _subjectIcon(idx, JsonHelpers.str(m['subjectName'])),
        assessments: items,
      );
    }).toList();

    return StudentGradesData(
      academicYear: JsonHelpers.str(data['academicYear'], fallback: '-'),
      semester: JsonHelpers.str(data['semester'], fallback: '-'),
      kkm: JsonHelpers.integer(data['kkm'], fallback: 75),
      overallAverage: JsonHelpers.decimal(data['overallAverage']),
      predicate: JsonHelpers.str(data['predicate'], fallback: '-'),
      passedCount: JsonHelpers.integer(data['passedCount']),
      tugasOverall: JsonHelpers.decimal(data['tugasOverall']),
      utsOverall: JsonHelpers.decimal(data['utsOverall']),
      subjects: subjects,
    );
  }

  Future<StudentReportCardData> fetchReportCard() async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.studentReportCard);
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    final Map<String, dynamic> att = JsonHelpers.asMap(data['attendance']);

    final List<ReportCardSubjectData> subjects =
        JsonHelpers.asList(data['subjects']).map((Map<String, dynamic> m) {
      return ReportCardSubjectData(
        subjectCode: JsonHelpers.str(m['subjectCode']),
        subjectName: JsonHelpers.str(m['subjectName']),
        kkm: JsonHelpers.integer(m['kkm'], fallback: 75),
        finalScore: JsonHelpers.decimal(m['finalScore']),
        predicate: JsonHelpers.str(m['predicate'], fallback: '-'),
        isPassing: m['isPassing'] == true,
        description: JsonHelpers.str(m['description']),
      );
    }).toList();

    return StudentReportCardData(
      studentName: JsonHelpers.str(data['studentName']),
      nis: JsonHelpers.str(data['nis']),
      className: JsonHelpers.str(data['className']),
      majorName: JsonHelpers.str(data['majorName']),
      academicYear: JsonHelpers.str(data['academicYear']),
      semester: JsonHelpers.str(data['semester']),
      homeroomTeacher:
          JsonHelpers.str(data['homeroomTeacher'], fallback: '-'),
      homeroomNote: JsonHelpers.str(data['homeroomNote']),
      overallAverage: JsonHelpers.decimal(data['overallAverage']),
      overallGrade: JsonHelpers.str(data['overallGrade'], fallback: '-'),
      hadirCount: JsonHelpers.integer(att['hadir']),
      izinCount: JsonHelpers.integer(att['izin']),
      sakitCount: JsonHelpers.integer(att['sakit']),
      alphaCount: JsonHelpers.integer(att['alpha']),
      subjects: subjects,
    );
  }

  Future<StudentProfileData> fetchProfile() async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.studentProfile);
    return _mapProfile(JsonHelpers.asMap(res['data']));
  }

  Future<StudentProfileData> updateProfile({
    String? photo,
    required String phone,
    String addressRegion = '',
    required String addressDetail,
  }) async {
    final Map<String, dynamic> res = await _client.put(
      ApiConstants.studentProfile,
      body: <String, dynamic>{
        'photo': photo,
        'phone': phone.trim(),
        'address_region': addressRegion.trim(),
        'address_detail': addressDetail.trim(),
      },
    );
    return _mapProfile(JsonHelpers.asMap(res['data']));
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _client.post(
      ApiConstants.studentChangePassword,
      body: <String, dynamic>{
        'current_password': currentPassword,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      },
    );
  }

  StudentProfileData _mapProfile(Map<String, dynamic> data) {
    final String academicYear = JsonHelpers.str(data['academic_year']);
    final String semester = JsonHelpers.str(data['semester']);
    AppSessionStore.instance.updateAcademicContext(
      academicYear: academicYear,
      semester: semester,
    );
    return StudentProfileData(
      id: JsonHelpers.str(data['id']),
      fullName: JsonHelpers.str(data['full_name']),
      nis: JsonHelpers.str(data['nis']),
      username: JsonHelpers.str(data['username']),
      email: JsonHelpers.str(data['email']),
      gender: JsonHelpers.str(data['gender']),
      birthPlace: JsonHelpers.str(data['birth_place']),
      birthDate: JsonHelpers.str(data['birth_date']),
      className: JsonHelpers.str(data['class_name'], fallback: '-'),
      majorName: JsonHelpers.str(data['major_name'], fallback: 'Umum'),
      academicYear: academicYear,
      semester: semester,
      homeroomTeacher: JsonHelpers.str(data['homeroom_teacher']),
      phone: JsonHelpers.str(data['phone']),
      addressRegion: JsonHelpers.str(data['address_region']),
      addressDetail: JsonHelpers.str(data['address_detail']),
      photo: data['photo']?.toString(),
    );
  }

  String _mapAssignmentStatus(String raw) {
    switch (raw.toUpperCase()) {
      case 'GRADED':
        return 'graded';
      case 'SUBMITTED':
      case 'LATE':
        return 'submitted';
      default:
        return 'active';
    }
  }

  IconData _subjectIcon(int index, String name) {
    final String lower = name.toLowerCase();
    if (lower.contains('biologi') || lower.contains('kimia')) {
      return Icons.biotech_rounded;
    }
    if (lower.contains('web') || lower.contains('pemrograman')) {
      return Icons.code_rounded;
    }
    if (lower.contains('basis data') || lower.contains('database')) {
      return Icons.storage_rounded;
    }
    if (lower.contains('inggris') || lower.contains('bahasa')) {
      return Icons.translate_rounded;
    }
    if (lower.contains('matematika')) {
      return Icons.calculate_outlined;
    }
    const List<IconData> fallbacks = <IconData>[
      Icons.menu_book_rounded,
      Icons.science_outlined,
      Icons.terminal_rounded,
      Icons.auto_stories_outlined,
    ];
    return fallbacks[index % fallbacks.length];
  }
}
