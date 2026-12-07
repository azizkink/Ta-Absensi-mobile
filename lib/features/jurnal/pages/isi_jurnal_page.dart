import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../data/journal_controller.dart';
import '../models/journal_models.dart';
import '../widgets/epic7_badges.dart';
import '../widgets/epic7_dialogs.dart';
import '../widgets/epic7_empty_states.dart';
import '../widgets/epic7_header.dart';
import '../widgets/epic7_toast.dart';

/// A1–A14, D1–D3, and Admin Corrected Read-Only Detail (2969:39569)
class IsiJurnalPage extends StatefulWidget {
  final JournalController controller;
  final JournalScheduleItem schedule;
  final bool initialShowValidationError;
  final bool autoFocusMateri;

  const IsiJurnalPage({
    super.key,
    required this.controller,
    required this.schedule,
    this.initialShowValidationError = false,
    this.autoFocusMateri = true,
  });

  @override
  State<IsiJurnalPage> createState() => _IsiJurnalPageState();
}

class _IsiJurnalPageState extends State<IsiJurnalPage> {
  static const int _maxDeskripsiLength = 1000;

  late JournalScheduleItem _item;
  late final TextEditingController _materiController;
  late final TextEditingController _deskripsiController;
  late final FocusNode _materiFocusNode;

  late String _initialMateri;
  late String _initialDeskripsi;

  bool _isSaving = false;
  bool _showValidationError = false;
  bool _justSavedSuccess = false;
  bool _justResentDraft = false;

  @override
  void initState() {
    super.initState();
    _item = widget.schedule;
    _initialMateri = _item.materi;
    _initialDeskripsi = _item.deskripsi;

    _materiController = TextEditingController(text: _item.materi);
    _deskripsiController = TextEditingController(text: _item.deskripsi);
    _materiFocusNode = FocusNode();
    _showValidationError = widget.initialShowValidationError;

    _materiController.addListener(_onFieldChanged);
    _deskripsiController.addListener(_onFieldChanged);

    // A1 · Auto-focus on Materi field when creating a new journal
    if (widget.autoFocusMateri &&
        !_isReadOnly &&
        _item.accessBlock == JournalAccessBlock.none &&
        _item.status == JournalStatus.belumDiisi &&
        !widget.initialShowValidationError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _materiFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _materiController.removeListener(_onFieldChanged);
    _deskripsiController.removeListener(_onFieldChanged);
    _materiController.dispose();
    _deskripsiController.dispose();
    _materiFocusNode.dispose();
    super.dispose();
  }

  bool get _isReadOnly => _item.isLocked || _item.isAdminCorrected;

  bool get _isEditMode =>
      !_isReadOnly &&
      (_item.status == JournalStatus.terisi || _justSavedSuccess);

  bool get _isDirty =>
      !_isReadOnly &&
      (_materiController.text.trim() != _initialMateri.trim() ||
          _deskripsiController.text.trim() != _initialDeskripsi.trim());

  bool get _hasValidInput =>
      _materiController.text.trim().isNotEmpty &&
      _deskripsiController.text.trim().isNotEmpty;

  void _onFieldChanged() {
    if (_showValidationError && _hasValidInput) {
      _showValidationError = false;
    }
    setState(() {});
  }

  Future<void> _handleBack() async {
    if (_isSaving) return;

    // D2 · Draft belum terkirim prompt when backing out of an unsent draft
    if (_item.status == JournalStatus.draft) {
      final retry = await Epic7Dialogs.showDraftFailed(context);
      if (!mounted) return;
      if (retry) {
        await _resendDraft();
        return;
      }
      Navigator.of(context).pop();
      return;
    }

    // D1 · Keluar tanpa menyimpan
    if (_isDirty) {
      final discard = await Epic7Dialogs.showUnsavedChanges(context);
      if (!mounted) return;
      if (!discard) return;
    }

    Navigator.of(context).pop();
  }

  Future<void> _handlePrimarySubmit() async {
    if (_isSaving) return;

    // A3 · Error validasi
    if (!_hasValidInput) {
      setState(() => _showValidationError = true);
      return;
    }

    // D3 · Konfirmasi simpan perubahan when already Terisi (A6)
    if (_isEditMode && _item.status == JournalStatus.terisi) {
      final confirmed = await Epic7Dialogs.showConfirmSaveChanges(context);
      if (!confirmed || !mounted) return;
    }

    // If currently a Draft, offer resend online
    if (_item.status == JournalStatus.draft && !widget.controller.simulateOffline) {
      await _resendDraft();
      return;
    }

    // A4 · Loading simpan
    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      _showValidationError = false;
    });

    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final updated = widget.controller.saveJournal(
      scheduleId: _item.id,
      materi: _materiController.text,
      deskripsi: _deskripsiController.text,
    );

    setState(() {
      _isSaving = false;
      _item = updated;
      _initialMateri = updated.materi;
      _initialDeskripsi = updated.deskripsi;
      if (updated.status == JournalStatus.draft) {
        _justSavedSuccess = false;
        _justResentDraft = false;
      } else {
        _justSavedSuccess = true;
      }
    });

    if (updated.status == JournalStatus.draft) {
      // A10 · Draft (koneksi putus)
      Epic7Toast.show(
        context,
        message:
            'Tersimpan sebagai draft, akan dikirim ulang begitu koneksi tersedia',
        type: Epic7ToastType.warning,
      );
    } else {
      // A5 · Berhasil
      Epic7Toast.show(
        context,
        message: 'Jurnal tersimpan',
        type: Epic7ToastType.success,
      );
    }
  }

  Future<void> _resendDraft() async {
    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    final updated = widget.controller.saveJournal(
      scheduleId: _item.id,
      materi: _materiController.text,
      deskripsi: _deskripsiController.text,
      forceOnline: true,
    );

    setState(() {
      _isSaving = false;
      _item = updated;
      _initialMateri = updated.materi;
      _initialDeskripsi = updated.deskripsi;
      _justResentDraft = true;
      _justSavedSuccess = true;
    });

    // A11 · Draft terkirim ulang
    Epic7Toast.show(
      context,
      message: 'Draft jurnal berhasil dikirim',
      type: Epic7ToastType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    // A12 / A13 / A14 · Access / Error guard screens
    if (_item.accessBlock != JournalAccessBlock.none) {
      return _buildAccessBlockScaffold(context);
    }

    // Frame 2969:39569 · Detail jurnal dikoreksi oleh Admin (read-only)
    if (_item.isAdminCorrected) {
      return _buildAdminCorrectedScaffold(context);
    }

    // Main Form / Locked View (A1–A11)
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundPrimary,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Epic7Header(
                      title: _headerTitle,
                      subtitle: IndonesianDateFormatter.fullDate(_item.date),
                      roleLabel: 'Guru Mapel',
                      showBackButton: true,
                      onBack: _handleBack,
                      bottomPadding: 56,
                    ),
                    Transform.translate(
                      offset: const Offset(0, -32),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildFormCard(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  String get _headerTitle {
    if (_item.isLocked) return 'Jurnal Mengajar';
    if (_item.status == JournalStatus.terisi && !_justSavedSuccess) {
      return 'Ubah Jurnal Mengajar';
    }
    return 'Isi Jurnal Mengajar';
  }

  Widget _buildFormCard() {
    final isKegiatan = _item.type == ScheduleType.kegiatan;
    final fieldsLocked = _isSaving || _item.isLocked;
    final charCount = _deskripsiController.text.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPrimary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Status Row (A5, A6, A10, A11)
          if (_buildTopStatusRow() != null) ...[
            _buildTopStatusRow()!,
            const SizedBox(height: 14),
          ],

          // Schedule Context Box (Pelajaran soft mauve or Kegiatan warm cream A8)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isKegiatan
                  ? AppColors.kegiatanCardBg
                  : AppColors.backgroundSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderLight, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        _item.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Epic7Badge.scheduleType(_item.type),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${IndonesianDateFormatter.shortFullDate(_item.date)} · ${_item.timeRange}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.home_outlined,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _item.className,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // A7 · Terkunci (lewat hari) banner
          if (_item.isLocked) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.backgroundSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 17,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Sudah tidak dapat diubah (lewat hari pengisian)',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // A9 · Guru tidak hadir (tanpa hambatan) info notice
          if (_item.isTeacherAbsent && !_item.isLocked) ...[
            const SizedBox(height: 14),
            const Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Isi keterangan tugas yang diberikan kepada siswa',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),

          // Materi Label & Field
          const Text(
            'Materi',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _materiController,
            focusNode: _materiFocusNode,
            enabled: !fieldsLocked,
            textInputAction: TextInputAction.next,
            style: TextStyle(
              color: fieldsLocked
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
              fontSize: 14,
            ),
            decoration: _inputDecoration(
              hint: 'Judul singkat materi hari ini',
              locked: fieldsLocked,
              hasError: _showValidationError &&
                  _materiController.text.trim().isEmpty,
            ),
          ),

          const SizedBox(height: 16),

          // Deskripsi Kegiatan Label + Counter
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Deskripsi Kegiatan',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
              Text(
                '$charCount/$_maxDeskripsiLength',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Stack(
            children: [
              TextField(
                controller: _deskripsiController,
                enabled: !fieldsLocked,
                maxLines: 5,
                minLines: 5,
                maxLength: _maxDeskripsiLength,
                buildCounter: (
                  _, {
                  required int currentLength,
                  required bool isFocused,
                  int? maxLength,
                }) =>
                    null,
                style: TextStyle(
                  color: fieldsLocked
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.5,
                ),
                decoration: _inputDecoration(
                  hint: 'Ceritakan kegiatan pembelajaran hari ini...',
                  locked: fieldsLocked,
                  hasError: _showValidationError &&
                      _deskripsiController.text.trim().isEmpty,
                  isMultiline: true,
                ),
              ),
              if (fieldsLocked)
                const Positioned(
                  top: 14,
                  right: 14,
                  child: Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),

          // A3 · Error validasi inline row
          if (_showValidationError) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: AppColors.statusError,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Materi dan deskripsi kegiatan wajib diisi',
                    style: TextStyle(
                      color: AppColors.statusError,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget? _buildTopStatusRow() {
    if (_item.isLocked) return null;

    // A10 · Draft (koneksi putus)
    if (_item.status == JournalStatus.draft) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Status pengiriman',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          Epic7Badge.draft(),
        ],
      );
    }

    // A11 · Draft terkirim ulang
    if (_justResentDraft) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Status pengiriman',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          Epic7Badge.terkirim(),
        ],
      );
    }

    // A5 · Berhasil (just saved)
    if (_justSavedSuccess) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Status',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          Epic7Badge.terisi(),
        ],
      );
    }

    // A6 · Mode ubah (hari yang sama)
    if (_item.status == JournalStatus.terisi) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Epic7Badge.terisi(),
          if (_item.filledAtTime != null)
            Epic7Badge.filledTime(_item.filledAtTime!),
        ],
      );
    }

    return null;
  }

  InputDecoration _inputDecoration({
    required String hint,
    required bool locked,
    required bool hasError,
    bool isMultiline = false,
  }) {
    final borderColor = hasError
        ? AppColors.statusError
        : (locked ? AppColors.borderLight : AppColors.borderLight);

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: AppColors.textTertiary,
        fontSize: 14,
      ),
      filled: true,
      fillColor: locked ? AppColors.backgroundSoft : AppColors.backgroundWhite,
      contentPadding: EdgeInsets.fromLTRB(
        16,
        14,
        locked && isMultiline ? 40 : 16,
        14,
      ),
      suffixIcon: locked && !isMultiline
          ? const Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: AppColors.textSecondary,
            )
          : null,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: borderColor,
          width: hasError ? 1.5 : 1,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.borderLight, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: hasError ? AppColors.statusError : AppColors.borderFocus,
          width: 1.8,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    // A7 · Terkunci (lewat hari) -> Outline "Tutup"
    if (_item.isLocked) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 18),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              backgroundColor: AppColors.backgroundWhite,
              side: const BorderSide(color: AppColors.brandPrimary, width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Tutup',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      );
    }

    // A4 · Loading simpan
    if (_isSaving) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 18),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: null,
            style: ElevatedButton.styleFrom(
              disabledBackgroundColor: AppColors.brandSecondary,
              disabledForegroundColor: AppColors.textWhite,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.textWhite,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'Menyimpan...',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Active / Disabled Primary CTA (A1 disabled style when empty & no error triggered yet,
    // or clickable when user taps to trigger A3 validation)
    final buttonLabel = _isEditMode ? 'Simpan Perubahan' : 'Simpan';
    final isVisuallyReady = _hasValidInput || _showValidationError;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 18),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: _handlePrimarySubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: isVisuallyReady
                ? AppColors.brandPrimary
                : AppColors.disabledButtonBg,
            foregroundColor: isVisuallyReady
                ? AppColors.textWhite
                : AppColors.textSecondary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            buttonLabel,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  /// Frame 2969:39569 · Detail jurnal · penanda Dikoreksi oleh Admin (read-only)
  Widget _buildAdminCorrectedScaffold(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Epic7Header(
                    title: 'Jurnal — ${_item.title}',
                    subtitle:
                        '${IndonesianDateFormatter.dayMonthYear(_item.date)} · ${_item.className}',
                    roleLabel: 'Guru Mata Pelajaran',
                    showBackButton: true,
                    bottomPadding: 56,
                  ),
                  Transform.translate(
                    offset: const Offset(0, -32),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundWhite,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppColors.brandPrimary.withValues(alpha: 0.06),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.statusBgInfo,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 1),
                                    child: Icon(
                                      Icons.lock_outline_rounded,
                                      size: 16,
                                      color: AppColors.statusInfo,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _item.adminCorrectedNote ??
                                          'Dikoreksi oleh Admin pada 29 Nov 2026, 10:12. Jurnal terkunci (hanya baca).',
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Materi',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundWhite,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
                              ),
                              child: Text(
                                _item.materi,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Deskripsi',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(minHeight: 110),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundWhite,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
                              ),
                              child: Text(
                                _item.deskripsi,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 18),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  Epic7Toast.show(
                    context,
                    message: 'Jurnal berhasil diunduh',
                    type: Epic7ToastType.success,
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  backgroundColor: AppColors.backgroundWhite,
                  side: const BorderSide(
                    color: AppColors.brandPrimary,
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Unduh',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// A12 · Guru pengganti ditolak, A13 · Jadwal tidak ditemukan, A14 · Tidak punya akses
  Widget _buildAccessBlockScaffold(BuildContext context) {
    final block = _item.accessBlock;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    final isNoAccess = block == JournalAccessBlock.noAccess;
    final isNotFound = block == JournalAccessBlock.scheduleNotFound;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: Column(
        children: [
          Epic7Header(
            title: 'Jurnal Mengajar',
            subtitle: isNoAccess
                ? null
                : IndonesianDateFormatter.fullDate(_item.date),
            roleLabel: 'Guru Mapel',
            showBackButton: !isNoAccess,
            bottomPadding: 28,
          ),
          Expanded(
            child: Center(
              child: Epic7StateIllustration(
                icon: isNotFound
                    ? Icons.calendar_today_outlined
                    : Icons.lock_outline_rounded,
                iconColor:
                    isNotFound ? AppColors.brandPrimary : AppColors.statusError,
                innerBgColor: isNotFound
                    ? AppColors.backgroundWhite
                    : AppColors.statusBgError,
                title: isNoAccess
                    ? 'Tidak Punya Akses'
                    : (isNotFound
                        ? 'Jadwal tidak ditemukan'
                        : 'Tidak Dapat Mengisi'),
                subtitle: isNoAccess
                    ? 'Anda tidak memiliki akses ke halaman ini'
                    : (isNotFound
                        ? 'Jadwal mungkin sudah dihapus atau diubah.'
                        : 'Jurnal jadwal ini hanya dapat diisi oleh guru yang terjadwal'),
                actionLabel: isNoAccess ? 'Kembali ke Beranda' : null,
                fullWidthAction: isNoAccess,
                onAction: isNoAccess
                    ? () {
                        widget.controller.setActiveTab(0);
                        Navigator.of(context).pop();
                      }
                    : null,
              ),
            ),
          ),
          if (!isNoAccess)
            Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 18),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    backgroundColor: AppColors.backgroundWhite,
                    side: const BorderSide(
                      color: AppColors.brandPrimary,
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Kembali',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
