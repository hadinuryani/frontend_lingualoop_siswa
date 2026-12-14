import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/responsive.dart';
import '../../../services/local_notification_service.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_error_banner.dart';
import '../models/class_models.dart';
import '../widgets/assignment_quiz_sections.dart';

/// Fitur 4 (Kuis/Tugas): Halaman mengerjakan kuis PG/Essay atau upload file tugas.
class AssignmentQuizScreen extends StatefulWidget {
  const AssignmentQuizScreen({super.key});

  @override
  State<AssignmentQuizScreen> createState() => _AssignmentQuizScreenState();
}

class _AssignmentQuizScreenState extends State<AssignmentQuizScreen> {
  final StudentPortalService _portalService = StudentPortalService();
  final ImagePicker _imagePicker = ImagePicker();
  final Map<int, int> _selectedPgAnswers = <int, int>{};
  final TextEditingController _essayController = TextEditingController();
  final Map<String, TextEditingController> _essayControllers =
      <String, TextEditingController>{};
  String? _attachedFileName;
  String? _uploadedFileUrl;
  bool _isUploadingFile = false;
  bool _isSubmitted = false;
  bool _isSubmitting = false;
  bool _isLoadingRemote = false;
  bool _initialized = false;
  Timer? _countdownTimer;
  int _remainingSeconds = 0;
  String? _loadErrorMessage;
  ClassAssignmentDetail? _detail;
  StudentSubmissionReview? _submissionReview;
  List<ClassAssignmentQuestion> _questions = <ClassAssignmentQuestion>[];

  static const ClassAssignmentItem _fallbackAssignment = ClassAssignmentItem(
    id: 'asg-1',
    title: 'Kuis Pemahaman Konsep Bab 1',
    typeLabel: 'Kuis',
    questionTypeLabel: 'Pilihan Ganda',
    status: 'active',
    deadlineText: 'Besok, 23:59 WIB',
    durationMinutes: 30,
    totalQuestions: 2,
  );

  static const List<Map<String, Object>> _samplePgQuestions =
      <Map<String, Object>>[
    <String, Object>{
      'question':
          'Manakah pendekatan arsitektur yang paling tepat untuk memisahkan tampilan UI dan pengelolaan logika bisnis agar mudah dirawat?',
      'options': <String>[
        'Menyatukan seluruh kode query database di dalam widget UI',
        'Memisahkan layer UI, state/controller, dan service/model',
        'Menyimpan seluruh data sensitif di local variable tanpa enkripsi',
        'Menghindari penggunaan komponen yang dapat dipakai ulang',
      ],
    },
    <String, Object>{
      'question':
          'Apa fungsi utama validasi input pada sisi client sebelum data dikirim ke server backend?',
      'options': <String>[
        'Menggantikan seluruh kebutuhan autentikasi dan otorisasi server',
        'Memberikan umpan balik instan kepada pengguna sebelum request API',
        'Menghapus kebutuhan validasi schema pada backend',
        'Memaksa aplikasi berjalan tanpa koneksi internet secara permanen',
      ],
    },
  ];

  static const ClassAssignmentItem _emptyAuthenticatedAssignment =
      ClassAssignmentItem(
    id: '',
    title: 'Detail Tugas',
    typeLabel: 'TUGAS',
    questionTypeLabel: '-',
    status: 'active',
    deadlineText: '-',
    durationMinutes: 0,
    totalQuestions: 0,
  );

  bool _isInvalidAuthenticatedAssignment(ClassAssignmentItem item) {
    return ApiClient.instance.isAuthenticated &&
        (item.id.trim().isEmpty || item.id == 'asg-1');
  }

  TextEditingController _essayControllerFor(String questionId) {
    return _essayControllers.putIfAbsent(
      questionId,
      () => TextEditingController(),
    );
  }

  bool _isMultipleChoiceQuestion(ClassAssignmentQuestion q) {
    final String upper = q.type.toUpperCase();
    return upper == 'MULTIPLE_CHOICE' ||
        upper == 'TRUE_FALSE' ||
        (upper.isEmpty && q.options.isNotEmpty);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    final ClassAssignmentItem item = args is ClassAssignmentItem
        ? args
        : (ApiClient.instance.isAuthenticated
            ? _emptyAuthenticatedAssignment
            : _fallbackAssignment);
    _isSubmitted = item.status != 'active';
    _remainingSeconds = item.durationMinutes > 0 ? item.durationMinutes * 60 : 0;

    if (ApiClient.instance.isAuthenticated) {
      _questions = <ClassAssignmentQuestion>[];
      _initialized = true;
      if (_isInvalidAuthenticatedAssignment(item)) {
        _loadErrorMessage = 'Tugas tidak valid atau ID tugas tidak ditemukan.';
      } else {
        _loadAssignmentData(item.id);
      }
    } else {
      _questions = _samplePgQuestions.asMap().entries.map((entry) {
        final int idx = entry.key;
        final Map<String, Object> q = entry.value;
        final List<String> opts = q['options']! as List<String>;
        return ClassAssignmentQuestion(
          id: 'sample-q-$idx',
          type: 'MULTIPLE_CHOICE',
          text: q['question']! as String,
          options: opts
              .asMap()
              .entries
              .map(
                (o) => ClassAssignmentOption(
                  key: String.fromCharCode(65 + o.key),
                  text: o.value,
                ),
              )
              .toList(),
        );
      }).toList();
      _initialized = true;
    }

    if (!_isSubmitted && _remainingSeconds > 0 && _loadErrorMessage == null) {
      _startCountdown();
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted || _isSubmitted) {
        t.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() => _remainingSeconds = 0);
        return;
      }
      setState(() => _remainingSeconds -= 1);
    });
  }

  Future<void> _loadAssignmentData(String assignmentId) async {
    setState(() {
      _isLoadingRemote = true;
      _loadErrorMessage = null;
    });
    try {
      final ClassAssignmentDetail detail =
          await _portalService.fetchAssignmentDetail(assignmentId);
      StudentSubmissionReview? review;
      if (_isSubmitted) {
        try {
          final StudentProfileData profile = await _portalService.fetchProfile();
          review = await _portalService.fetchMyAssignmentSubmission(
            assignmentId,
            myStudentId: profile.id,
          );
        } catch (_) {
          // Abaikan jika endpoint submission review belum tersedia.
        }
      }
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _questions = detail.questions;
        _submissionReview = review;
        if (review != null) {
          if (review.submittedFileName.isNotEmpty) {
            _attachedFileName = review.submittedFileName;
          }
          if (review.submittedFileUrl.isNotEmpty) {
            _uploadedFileUrl = review.submittedFileUrl;
          }
          for (int i = 0; i < _questions.length; i++) {
            final ClassAssignmentQuestion q = _questions[i];
            final String? chosenKey = review.selectedOptions[q.id];
            if (chosenKey != null && chosenKey.isNotEmpty) {
              final int optIdx = q.options.indexWhere(
                (ClassAssignmentOption o) =>
                    o.key.toUpperCase() == chosenKey.toUpperCase(),
              );
              if (optIdx >= 0) _selectedPgAnswers[i] = optIdx;
            }
            final String? essayTxt = review.essayAnswers[q.id];
            if (essayTxt != null && essayTxt.isNotEmpty) {
              final TextEditingController ctrl = _essayControllerFor(q.id);
              if (ctrl.text.isEmpty) ctrl.text = essayTxt;
              if (_essayController.text.isEmpty) {
                _essayController.text = essayTxt;
              }
            }
          }
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadErrorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _loadErrorMessage = 'Gagal memuat detail tugas dari server.',
      );
    } finally {
      if (mounted) setState(() => _isLoadingRemote = false);
    }
  }

  Future<void> _pickAndUploadAttachment() async {
    if (_isSubmitted || _isUploadingFile) return;

    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Pilih Foto dari Galeri'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Ambil Foto dengan Kamera'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );
    if (source == null || !mounted) return;

    final XFile? picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked == null || !mounted) return;

    if (!ApiClient.instance.isAuthenticated) {
      setState(() => _attachedFileName = picked.name);
      return;
    }

    setState(() => _isUploadingFile = true);
    try {
      final Map<String, String> uploaded = await _portalService.uploadFile(
        filePath: picked.path,
        resourceType: 'submissions',
      );
      if (!mounted) return;
      setState(() {
        _uploadedFileUrl = uploaded['url'];
        _attachedFileName = (uploaded['name']?.isNotEmpty ?? false)
            ? uploaded['name']
            : picked.name;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengunggah lampiran: ${e.message}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploadingFile = false);
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _essayController.dispose();
    for (final TextEditingController c in _essayControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _confirmSubmit(ClassAssignmentItem item) async {
    if (_isInvalidAuthenticatedAssignment(item)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas tidak valid dan tidak dapat dikumpulkan.'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Kumpulkan Jawaban?'),
          content: Text(
            'Pastikan seluruh jawaban untuk "${item.title}" sudah diperiksa sebelum dikumpulkan.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Periksa Lagi'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Ya, Kumpulkan'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isSubmitting = true);

    try {
      if (ApiClient.instance.isAuthenticated) {
        final List<Map<String, dynamic>> answers = <Map<String, dynamic>>[];
        final String effectiveSubType =
            (_detail?.submissionType ?? '').toUpperCase();
        final bool isBothMode = effectiveSubType == 'BOTH';
        final bool isFileOnly = effectiveSubType == 'FILE' ||
            (effectiveSubType.isEmpty &&
                item.questionTypeLabel.toLowerCase().contains('upload'));
        final bool hasExplicitEssayQuestions =
            _questions.any((ClassAssignmentQuestion q) => !_isMultipleChoiceQuestion(q));

        for (int i = 0; i < _questions.length; i++) {
          final ClassAssignmentQuestion q = _questions[i];
          if (_isMultipleChoiceQuestion(q)) {
            if (!isFileOnly || isBothMode) {
              final int? sel = _selectedPgAnswers[i];
              if (sel != null && sel < q.options.length) {
                answers.add(<String, dynamic>{
                  'questionId': q.id,
                  'selectedOption': q.options[sel].key,
                });
              }
            }
          } else {
            final String text = _essayControllers[q.id]?.text.trim() ?? '';
            if (text.isNotEmpty) {
              answers.add(<String, dynamic>{
                'questionId': q.id,
                'answerText': text,
              });
            }
          }
        }

        if (!hasExplicitEssayQuestions &&
            (isFileOnly || isBothMode) &&
            _essayController.text.trim().isNotEmpty &&
            _questions.isNotEmpty) {
          answers.add(<String, dynamic>{
            'questionId': _questions.first.id,
            'answerText': _essayController.text.trim(),
          });
        }

        await _portalService.submitAssignment(
          assignmentId: item.id,
          submittedFileUrl: _uploadedFileUrl ?? '',
          submittedFileName: _attachedFileName ?? '',
          answers: answers,
        );
      }

      if (!mounted) return;
      _countdownTimer?.cancel();
      LocalNotificationService.instance.cancelTaskReminder(item.id);
      setState(() => _isSubmitted = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Jawaban "${item.title}" berhasil dikumpulkan.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengumpulkan jawaban. Silakan coba lagi.'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    final ClassAssignmentItem item = args is ClassAssignmentItem
        ? args
        : (ApiClient.instance.isAuthenticated
            ? _emptyAuthenticatedAssignment
            : _fallbackAssignment);
    final bool isInvalidAuthItem = _isInvalidAuthenticatedAssignment(item);

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color canvasColor =
        isDark ? AppColors.darkBg : AppColors.lightCanvas;
    final Color surfaceColor = isDark ? AppColors.darkCard : AppColors.lightBg;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color titleColor =
        isDark ? AppColors.darkText : AppColors.lightText;
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    final String effectiveSubType =
        (_detail?.submissionType ?? '').toUpperCase();
    final bool showPgQuestions =
        _questions.any((ClassAssignmentQuestion q) => _isMultipleChoiceQuestion(q));
    final bool showEssayQuestions =
        _questions.any((ClassAssignmentQuestion q) => !_isMultipleChoiceQuestion(q));
    final bool showUploadBox = effectiveSubType == 'FILE' ||
        effectiveSubType == 'BOTH' ||
        (effectiveSubType.isEmpty &&
            (item.questionTypeLabel.toLowerCase().contains('essay') ||
                item.questionTypeLabel.toLowerCase().contains('upload')));
    final bool showEssayAndUpload = showUploadBox || showEssayQuestions;
    final String? teacherAttachmentUrl = AppHelpers.resolveMediaUrl(
      _detail?.attachmentUrl,
      ApiConstants.baseUrl,
    );
    final String teacherAttachmentName =
        (_detail?.attachmentName.trim().isNotEmpty ?? false)
            ? _detail!.attachmentName.trim()
            : 'Lampiran Tugas';

    final String resolvedTitle =
        (_detail?.title.isNotEmpty ?? false) ? _detail!.title : item.title;
    final String resolvedDeadline =
        (_detail?.deadlineText.isNotEmpty ?? false)
            ? _detail!.deadlineText
            : item.deadlineText;
    final int resolvedQuestionCount =
        _questions.isNotEmpty ? _questions.length : item.totalQuestions;
    final double? finalScore = _submissionReview?.totalScore ??
        item.score?.toDouble();

    final String statusChipText = _isSubmitted
        ? (finalScore != null
            ? 'Nilai ${finalScore.toStringAsFixed(finalScore.truncateToDouble() == finalScore ? 0 : 1)}'
            : 'Terkirim')
        : (_remainingSeconds > 0
            ? AppHelpers.formatCountdown(_remainingSeconds)
            : 'Aktif');

    final List<String> metaParts = <String>[
      'Batas: $resolvedDeadline',
      if (resolvedQuestionCount > 0) '$resolvedQuestionCount soal',
      if (item.durationMinutes > 0) '${item.durationMinutes} menit',
    ];

    final String essayPromptText = _questions.isNotEmpty &&
            _questions.first.text.trim().isNotEmpty
        ? _questions.first.text.trim()
        : ((_detail?.description.trim().isNotEmpty ?? false)
            ? _detail!.description.trim()
            : (ApiClient.instance.isAuthenticated
                ? 'Kerjakan tugas sesuai instruksi guru dan unggah lampiran hasil pekerjaanmu.'
                : 'Jelaskan alur pemisahan data dan state management pada modul yang telah dipelajari, lalu lampirkan dokumen hasil analisis dalam format PDF.'));

    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Text(
          resolvedTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    _isSubmitted
                        ? Icons.check_circle_outline_rounded
                        : Icons.timer_outlined,
                    size: 16,
                    color: _isSubmitted
                        ? AppColors.primaryStrong
                        : (_remainingSeconds > 0 && _remainingSeconds <= 60
                            ? AppColors.danger
                            : titleColor),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    statusChipText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _isSubmitted
                          ? AppColors.primaryStrong
                          : (_remainingSeconds > 0 && _remainingSeconds <= 60
                              ? AppColors.danger
                              : titleColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: borderColor),
        ),
      ),
      body: ListView(
        padding: AppResponsive.centeredPagePadding(
          context,
          maxWidth: 760,
          bottom: 32,
        ),
        children: <Widget>[
          if (_isLoadingRemote) ...<Widget>[
            const LinearProgressIndicator(
              minHeight: 2.5,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
          ],
          if (_loadErrorMessage != null) ...<Widget>[
            AppErrorBanner(
              message: _loadErrorMessage!,
              onRetry: isInvalidAuthItem
                  ? null
                  : () => _loadAssignmentData(item.id),
            ),
            const SizedBox(height: 12),
          ],
          AssignmentHeaderCard(
            item: item,
            resolvedTitle: resolvedTitle,
            metaParts: metaParts,
            description: _detail?.description,
            showDescription: !showEssayAndUpload || showEssayQuestions,
            isSubmitted: _isSubmitted,
            teacherAttachmentUrl: teacherAttachmentUrl,
            teacherAttachmentName: teacherAttachmentName,
            teacherNotes: _submissionReview?.teacherNotes,
          ),
          const SizedBox(height: 16),
          if (showPgQuestions)
            ...List<Widget>.generate(_questions.length, (int qIndex) {
              final ClassAssignmentQuestion q = _questions[qIndex];
              if (!_isMultipleChoiceQuestion(q)) {
                return const SizedBox.shrink();
              }
              return AssignmentMcqQuestionCard(
                questionNumber: qIndex + 1,
                question: q,
                selectedOptionIndex: _selectedPgAnswers[qIndex],
                isSubmitted: _isSubmitted,
                onSelectOption: (int optIdx) =>
                    setState(() => _selectedPgAnswers[qIndex] = optIdx),
              );
            }),
          if (!showPgQuestions &&
              !showEssayAndUpload &&
              _questions.isEmpty &&
              !_isLoadingRemote &&
              !isInvalidAuthItem)
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Belum ada butir soal pada tugas ini.',
                style: TextStyle(fontSize: 13, color: bodyColor),
              ),
            ),
          if (showEssayQuestions)
            ...List<Widget>.generate(_questions.length, (int qIndex) {
              final ClassAssignmentQuestion q = _questions[qIndex];
              if (_isMultipleChoiceQuestion(q)) {
                return const SizedBox.shrink();
              }
              return AssignmentEssayQuestionCard(
                questionNumber: qIndex + 1,
                question: q,
                controller: _essayControllerFor(q.id),
                isSubmitted: _isSubmitted,
              );
            }),
          if (showUploadBox)
            AssignmentFileUploadCard(
              showPromptAndSummary: !showEssayQuestions,
              promptText: essayPromptText,
              summaryController: _essayController,
              isSubmitted: _isSubmitted,
              isUploadingFile: _isUploadingFile,
              attachedFileName: _attachedFileName,
              onPickAttachment: _pickAndUploadAttachment,
              onClearAttachment: () => setState(() {
                _attachedFileName = null;
                _uploadedFileUrl = null;
              }),
            ),
          const SizedBox(height: 18),
          AppButton(
            label: _isSubmitted
                ? 'Jawaban Sudah Dikumpulkan'
                : 'Kumpulkan Jawaban',
            icon: _isSubmitted
                ? Icons.check_circle_rounded
                : Icons.send_rounded,
            isLoading: _isSubmitting,
            onPressed: (_isSubmitted ||
                    _isSubmitting ||
                    _isUploadingFile ||
                    isInvalidAuthItem)
                ? null
                : () => _confirmSubmit(item),
          ),
        ],
      ),
    );
  }
}
