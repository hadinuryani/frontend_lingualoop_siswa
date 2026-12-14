import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../widgets/app_card.dart';
import '../models/class_models.dart';

InputDecoration _assignmentEssayInputDecoration({
  required String hintText,
  required bool isDark,
  required Color bodyColor,
  required Color borderColor,
}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(fontSize: 13, color: bodyColor),
    filled: true,
    fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurfaceMuted,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: borderColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: borderColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(
        color: AppColors.primary,
        width: 1.5,
      ),
    ),
  );
}

/// Kartu ringkasan metadata, deskripsi, lampiran guru, dan catatan nilai tugas/kuis.
class AssignmentHeaderCard extends StatelessWidget {
  final ClassAssignmentItem item;
  final String resolvedTitle;
  final List<String> metaParts;
  final String? description;
  final bool showDescription;
  final bool isSubmitted;
  final String? teacherAttachmentUrl;
  final String teacherAttachmentName;
  final String? teacherNotes;

  const AssignmentHeaderCard({
    super.key,
    required this.item,
    required this.resolvedTitle,
    required this.metaParts,
    this.description,
    required this.showDescription,
    required this.isSubmitted,
    this.teacherAttachmentUrl,
    required this.teacherAttachmentName,
    this.teacherNotes,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.darkText : AppColors.lightText;
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${item.typeLabel} • ${item.questionTypeLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: bodyColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isSubmitted ? 'Sudah Dikumpulkan' : 'Aktif',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryStrong,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            resolvedTitle,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            metaParts.join(' • '),
            style: TextStyle(fontSize: 13, color: bodyColor),
          ),
          if (showDescription &&
              (description?.trim().isNotEmpty ?? false)) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              description!.trim(),
              style: TextStyle(fontSize: 13, height: 1.4, color: bodyColor),
            ),
          ],
          if (teacherAttachmentUrl != null) ...<Widget>[
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () async {
                await Clipboard.setData(
                  ClipboardData(text: teacherAttachmentUrl!),
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Tautan lampiran disalin: $teacherAttachmentName',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurface
                      : AppColors.lightSurfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.attach_file_rounded,
                      size: 16,
                      color: AppColors.primaryStrong,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        teacherAttachmentName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Salin Tautan',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryStrong,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (teacherNotes != null && teacherNotes!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Catatan Guru: $teacherNotes',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: titleColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Kartu satu butir soal pilihan ganda / benar-salah.
class AssignmentMcqQuestionCard extends StatelessWidget {
  final int questionNumber;
  final ClassAssignmentQuestion question;
  final int? selectedOptionIndex;
  final bool isSubmitted;
  final ValueChanged<int> onSelectOption;

  const AssignmentMcqQuestionCard({
    super.key,
    required this.questionNumber,
    required this.question,
    required this.selectedOptionIndex,
    required this.isSubmitted,
    required this.onSelectOption,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.darkText : AppColors.lightText;
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final String? resolvedImg = AppHelpers.resolveMediaUrl(
      question.imageUrl,
      ApiConstants.baseUrl,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  'Soal $questionNumber',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryStrong,
                  ),
                ),
                const Spacer(),
                Text(
                  '${question.points} poin',
                  style: TextStyle(fontSize: 12, color: bodyColor),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              question.text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.45,
                color: titleColor,
              ),
            ),
            if (resolvedImg != null) ...<Widget>[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  resolvedImg,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ],
            const SizedBox(height: 12),
            ...List<Widget>.generate(question.options.length, (int optIdx) {
              final ClassAssignmentOption opt = question.options[optIdx];
              final bool isSelected = selectedOptionIndex == optIdx;
              final String optionPrefix =
                  opt.key.isNotEmpty ? opt.key : String.fromCharCode(65 + optIdx);

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: isSubmitted ? null : () => onSelectOption(optIdx),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : (isDark
                              ? AppColors.darkSurface
                              : AppColors.lightSurfaceMuted),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : borderColor,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? AppColors.primary : bodyColor,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            optionPrefix,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? Colors.white : titleColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            opt.text,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Kartu satu butir soal uraian/essay dengan text field jawaban.
class AssignmentEssayQuestionCard extends StatelessWidget {
  final int questionNumber;
  final ClassAssignmentQuestion question;
  final TextEditingController controller;
  final bool isSubmitted;

  const AssignmentEssayQuestionCard({
    super.key,
    required this.questionNumber,
    required this.question,
    required this.controller,
    required this.isSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.darkText : AppColors.lightText;
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  'Soal Essay $questionNumber',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryStrong,
                  ),
                ),
                const Spacer(),
                Text(
                  '${question.points} poin',
                  style: TextStyle(fontSize: 12, color: bodyColor),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              question.text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.45,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              enabled: !isSubmitted,
              maxLines: 5,
              style: TextStyle(fontSize: 14, color: titleColor),
              decoration: _assignmentEssayInputDecoration(
                hintText: 'Tuliskan jawabanmu di sini...',
                isDark: isDark,
                bodyColor: bodyColor,
                borderColor: borderColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu unggah lampiran foto tugas dan ringkasan jawaban opsional.
class AssignmentFileUploadCard extends StatelessWidget {
  final bool showPromptAndSummary;
  final String promptText;
  final TextEditingController summaryController;
  final bool isSubmitted;
  final bool isUploadingFile;
  final String? attachedFileName;
  final VoidCallback onPickAttachment;
  final VoidCallback onClearAttachment;

  const AssignmentFileUploadCard({
    super.key,
    required this.showPromptAndSummary,
    required this.promptText,
    required this.summaryController,
    required this.isSubmitted,
    required this.isUploadingFile,
    required this.attachedFileName,
    required this.onPickAttachment,
    required this.onClearAttachment,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.darkText : AppColors.lightText;
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (showPromptAndSummary) ...<Widget>[
            const Text(
              'Instruksi & Pertanyaan Tugas',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryStrong,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              promptText,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.45,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: summaryController,
              enabled: !isSubmitted,
              maxLines: 5,
              style: TextStyle(fontSize: 14, color: titleColor),
              decoration: _assignmentEssayInputDecoration(
                hintText: 'Tuliskan ringkasan jawabanmu di sini...',
                isDark: isDark,
                bodyColor: bodyColor,
                borderColor: borderColor,
              ),
            ),
            const SizedBox(height: 14),
          ],
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface
                  : AppColors.lightSurfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: isUploadingFile
                      ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primaryStrong,
                          ),
                        )
                      : const Icon(
                          Icons.upload_file_rounded,
                          color: AppColors.primaryStrong,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        attachedFileName ?? 'Lampiran Foto Tugas (Opsional)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isUploadingFile
                            ? 'Mengunggah lampiran ke server...'
                            : (attachedFileName != null
                                ? 'Siap dikirim bersama jawaban'
                                : 'Ambil foto atau pilih gambar hasil tugas'),
                        style: TextStyle(fontSize: 12, color: bodyColor),
                      ),
                    ],
                  ),
                ),
                if (!isSubmitted)
                  TextButton(
                    onPressed: isUploadingFile
                        ? null
                        : (attachedFileName != null
                            ? onClearAttachment
                            : onPickAttachment),
                    child: Text(
                      attachedFileName == null ? 'Pilih Foto' : 'Hapus',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryStrong,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
