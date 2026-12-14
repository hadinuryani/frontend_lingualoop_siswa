import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/utils/json_helpers.dart';
import '../features/attendance/models/attendance_models.dart';
import '../features/classes/models/class_models.dart';

class StudentAttendanceData {
  final int presentRate;
  final int hadirCount;
  final int izinSakitCount;
  final int alphaCount;
  final List<AttendanceRecordItem> records;
  final List<AttendanceLeaveItem> leaveRequests;

  const StudentAttendanceData({
    required this.presentRate,
    required this.hadirCount,
    required this.izinSakitCount,
    required this.alphaCount,
    required this.records,
    required this.leaveRequests,
  });
}

class ScanQrResultData {
  final String sessionId;
  final String classId;
  final String subjectId;
  final String subjectClassId;
  final String subjectName;
  final String teacherName;
  final String room;
  final String scheduleDay;
  final String scheduleTime;
  final int meetingNumber;
  final String meetingTitle;
  final String status;
  final String scannedAt;
  final double? distanceMeters;

  const ScanQrResultData({
    required this.sessionId,
    required this.classId,
    required this.subjectId,
    this.subjectClassId = '',
    required this.subjectName,
    this.teacherName = '',
    this.room = '',
    this.scheduleDay = '',
    this.scheduleTime = '',
    required this.meetingNumber,
    required this.meetingTitle,
    this.status = 'H',
    this.scannedAt = '',
    this.distanceMeters,
  });
}

/// Service fitur Absensi QR, riwayat pertemuan kelas, & pengajuan izin siswa.
class AttendanceService {
  final ApiClient _client;

  AttendanceService({ApiClient? client})
      : _client = client ?? ApiClient.instance;

  Future<ScanQrResultData> scanQr({
    required String qrToken,
    double? latitude,
    double? longitude,
  }) async {
    final Map<String, dynamic> res = await _client.post(
      ApiConstants.scanAttendanceQr,
      body: <String, dynamic>{
        'qrToken': qrToken.trim(),
        'latitude': ?latitude,
        'longitude': ?longitude,
      },
    );

    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    return ScanQrResultData(
      sessionId: JsonHelpers.str(data['sessionId']),
      classId: JsonHelpers.str(data['classId']),
      subjectId: JsonHelpers.str(data['subjectId']),
      subjectClassId: JsonHelpers.str(data['subjectClassId']),
      subjectName: JsonHelpers.str(data['subjectName']),
      teacherName: JsonHelpers.str(data['teacherName']),
      room: JsonHelpers.str(data['room']),
      scheduleDay: JsonHelpers.str(data['scheduleDay']),
      scheduleTime: JsonHelpers.str(data['scheduleTime']),
      meetingNumber: JsonHelpers.integer(data['meetingNumber']),
      meetingTitle: JsonHelpers.str(data['meetingTitle']),
      status: JsonHelpers.str(data['status'], fallback: 'H'),
      scannedAt: JsonHelpers.str(data['scannedAt']),
      distanceMeters: JsonHelpers.nullableDecimal(data['distanceMeters']),
    );
  }

  Future<StudentAttendanceData> fetchMyAttendance() async {
    final Map<String, dynamic> res =
        await _client.get(ApiConstants.myAttendance);
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    final Map<String, dynamic> summary = JsonHelpers.asMap(data['summary']);

    final List<AttendanceRecordItem> records =
        JsonHelpers.asList(data['records']).map((Map<String, dynamic> m) {
      final String rawNote = JsonHelpers.str(m['note']);
      return AttendanceRecordItem(
        id: JsonHelpers.str(m['sessionId']),
        subjectName: JsonHelpers.str(m['subjectName']),
        meetingTitle: JsonHelpers.str(m['meetingTitle']),
        meetingNumber: JsonHelpers.integer(m['meetingNumber']),
        dateText: JsonHelpers.str(m['dateText'], fallback: '-'),
        timeText: JsonHelpers.str(m['timeText'], fallback: '-'),
        status: JsonHelpers.str(m['status'], fallback: 'A'),
        note: rawNote.isEmpty ? null : rawNote,
      );
    }).toList();

    final List<AttendanceLeaveItem> leaves =
        JsonHelpers.asList(data['leaveRequests'])
            .map((Map<String, dynamic> m) {
      return AttendanceLeaveItem(
        id: JsonHelpers.str(m['id']),
        subjectName:
            JsonHelpers.str(m['subjectName'], fallback: 'Izin Kelas'),
        type: JsonHelpers.str(m['leaveType'], fallback: 'I'),
        dateText: JsonHelpers.str(m['dateRangeText']),
        reason: JsonHelpers.str(m['reason']),
        approvalStatus:
            JsonHelpers.str(m['approvalStatus'], fallback: 'Menunggu'),
      );
    }).toList();

    return StudentAttendanceData(
      presentRate: JsonHelpers.integer(summary['presentRate'], fallback: 100),
      hadirCount: JsonHelpers.integer(summary['hadirCount']),
      izinSakitCount: JsonHelpers.integer(summary['izinSakitCount']),
      alphaCount: JsonHelpers.integer(summary['alphaCount']),
      records: records,
      leaveRequests: leaves,
    );
  }

  Future<List<ClassMeetingAttendanceItem>> fetchClassAttendance({
    required String classId,
    String? subjectId,
  }) async {
    final Map<String, dynamic> res = await _client.get(
      ApiConstants.myClassAttendance(classId, subjectId: subjectId),
    );
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    return JsonHelpers.asList(data['meetings']).map((Map<String, dynamic> m) {
      return ClassMeetingAttendanceItem(
        meetingNumber: JsonHelpers.integer(m['meetingNumber']),
        title: JsonHelpers.str(m['meetingTitle']),
        dateText: JsonHelpers.str(m['dateText'], fallback: '-'),
        timeText: JsonHelpers.str(m['timeText'], fallback: '-'),
        status: JsonHelpers.str(m['status'], fallback: 'A'),
      );
    }).toList();
  }

  Future<AttendanceLeaveItem> createLeaveRequest({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
    String attachmentUrl = '',
    String attachmentName = '',
  }) async {
    final Map<String, dynamic> res = await _client.post(
      ApiConstants.leaveRequests,
      body: <String, dynamic>{
        'leaveType': leaveType,
        'startDate': startDate,
        'endDate': endDate,
        'reason': reason.trim(),
        if (attachmentUrl.isNotEmpty) 'attachmentUrl': attachmentUrl,
        if (attachmentName.isNotEmpty) 'attachmentName': attachmentName,
      },
    );
    final Map<String, dynamic> m = JsonHelpers.asMap(res['data']);
    return AttendanceLeaveItem(
      id: JsonHelpers.str(m['id']),
      subjectName: JsonHelpers.str(m['subjectName'], fallback: 'Izin Kelas'),
      type: JsonHelpers.str(m['leaveType'], fallback: leaveType),
      dateText: JsonHelpers.str(m['dateRangeText'], fallback: startDate),
      reason: JsonHelpers.str(m['reason'], fallback: reason),
      approvalStatus:
          JsonHelpers.str(m['approvalStatus'], fallback: 'Menunggu'),
    );
  }
}
