import 'package:material_ui/material_ui.dart';

/// Satu komponen nilai tugas, kuis, UTS, atau UAS pada sebuah mata pelajaran.
class GradeAssessmentItem {
  final String id;
  final String title;
  final String category; // 'Tugas' | 'Kuis' | 'UTS' | 'UAS'
  final String date;
  final double score;
  final double maxScore;
  final String? teacherNote;

  const GradeAssessmentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.score,
    this.maxScore = 100,
    this.teacherNote,
  });
}

/// Ringkasan nilai siswa untuk satu mata pelajaran beserta daftar penilaiannya.
class SubjectGradeSummary {
  final String subjectId;
  final String subjectName;
  final String subjectCode;
  final String teacherName;
  final int kkm;
  final double averageScore;
  final double tugasAvg;
  final double kuisAvg;
  final double? utsScore;
  final double? uasScore;
  final Color accentColor;
  final IconData icon;
  final List<GradeAssessmentItem> assessments;

  const SubjectGradeSummary({
    required this.subjectId,
    required this.subjectName,
    required this.subjectCode,
    required this.teacherName,
    this.kkm = 75,
    required this.averageScore,
    required this.tugasAvg,
    required this.kuisAvg,
    this.utsScore,
    this.uasScore,
    required this.accentColor,
    required this.icon,
    this.assessments = const [],
  });

  bool get isAboveKkm => averageScore >= kkm;

  String get predicate {
    if (averageScore >= 90) return 'A';
    if (averageScore >= 80) return 'B';
    if (averageScore >= 75) return 'C';
    return 'D';
  }
}
