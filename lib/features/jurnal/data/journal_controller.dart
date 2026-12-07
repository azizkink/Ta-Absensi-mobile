import 'package:flutter/foundation.dart';
import '../models/journal_models.dart';

class JournalController extends ChangeNotifier {
  /// Reference "today" matching Figma Epic 7 design: Senin, 30 November 2026
  final DateTime today = DateTime(2026, 11, 30);

  DateTime _selectedScheduleDate = DateTime(2026, 11, 30);
  DateTime _selectedHistoryMonth = DateTime(2026, 11, 1);
  JournalFilterState _filter = const JournalFilterState();
  HistoryViewMode _historyViewMode = HistoryViewMode.normal;
  bool _simulateOffline = false;
  int _activeTabIndex = 2; // Default to Jadwal tab (B1)

  late List<JournalScheduleItem> _schedules;
  late List<JournalNotificationItem> _notifications;

  JournalController() {
    _seedInitialData();
  }

  DateTime get selectedScheduleDate => _selectedScheduleDate;
  DateTime get selectedHistoryMonth => _selectedHistoryMonth;
  JournalFilterState get filter => _filter;
  HistoryViewMode get historyViewMode => _historyViewMode;
  bool get simulateOffline => _simulateOffline;
  int get activeTabIndex => _activeTabIndex;

  List<JournalScheduleItem> get allSchedules => List.unmodifiable(_schedules);
  List<JournalNotificationItem> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadNotificationCount =>
      _notifications.where((n) => n.isUnread).length;

  bool get isSelectedDateToday =>
      IndonesianDateFormatter.isSameDay(_selectedScheduleDate, today);

  List<String> get availableClasses => const [
        'Semua',
        'XI IPA 2',
        'X IPA 1',
        'XI IPS 1',
        'XII IPA 1',
        'X RPL 1',
      ];

  List<String> get availableSubjects => const [
        'Semua',
        'Matematika Wajib',
        'Matematika Peminatan',
        'Fisika',
      ];

  void _seedInitialData() {
    _schedules = [
      // === Senin, 30 November 2026 (Hari Ini - B1) ===
      JournalScheduleItem(
        id: 'sch_today_1',
        title: 'Upacara Bendera',
        type: ScheduleType.kegiatan,
        className: 'XI IPA 2',
        date: DateTime(2026, 11, 30),
        startTime: '07:00',
        endTime: '07:45',
        status: JournalStatus.belumDiisi,
      ),
      JournalScheduleItem(
        id: 'sch_today_2',
        title: 'Matematika Wajib',
        type: ScheduleType.pelajaran,
        className: 'XI IPA 2',
        date: DateTime(2026, 11, 30),
        startTime: '07:45',
        endTime: '09:15',
        status: JournalStatus.terisi,
        materi: 'Persamaan Linear Dua Variabel',
        deskripsi:
            'Siswa mengerjakan latihan soal substitusi dan eliminasi secara berkelompok. Tugas rumah: halaman 42 nomor 1–5.',
        filledAtTime: '09:12',
      ),
      JournalScheduleItem(
        id: 'sch_today_3',
        title: 'Matematika Wajib',
        type: ScheduleType.pelajaran,
        className: 'X IPA 1',
        date: DateTime(2026, 11, 30),
        startTime: '09:30',
        endTime: '11:00',
        status: JournalStatus.belumDiisi,
      ),
      JournalScheduleItem(
        id: 'sch_today_4',
        title: 'Matematika Peminatan',
        type: ScheduleType.pelajaran,
        className: 'XII IPA 1',
        date: DateTime(2026, 11, 30),
        startTime: '11:15',
        endTime: '12:45',
        status: JournalStatus.terisi,
        materi: 'Limit Fungsi Trigonometri',
        deskripsi:
            'Pembahasan sifat dasar limit fungsi trigonometri dan pengerjaan 8 soal latihan di papan tulis.',
        filledAtTime: '12:40',
      ),

      // === Sabtu, 28 November 2026 (Riwayat C1 + Detail Admin Corrected) ===
      JournalScheduleItem(
        id: 'sch_28_1',
        title: 'Upacara Bendera',
        type: ScheduleType.kegiatan,
        className: 'XI IPA 2',
        date: DateTime(2026, 11, 28),
        startTime: '07:00',
        endTime: '07:45',
        status: JournalStatus.terisi,
        materi: 'Pembina upacara dan petugas',
        deskripsi:
            'Pelaksanaan upacara bendera berjalan tertib bersama pembina upacara dan petugas dari kelas XI IPA 2.',
        filledAtTime: '07:50',
        isLocked: true,
      ),
      JournalScheduleItem(
        id: 'sch_28_admin',
        title: 'Matematika Wajib',
        type: ScheduleType.pelajaran,
        className: 'X RPL 1',
        date: DateTime(2026, 11, 28),
        startTime: '09:00',
        endTime: '10:30',
        status: JournalStatus.terisi,
        materi: 'Persamaan Kuadrat',
        deskripsi: 'Pengenalan rumus ABC dan latihan soal 1–5.',
        filledAtTime: '10:15',
        isLocked: true,
        isAdminCorrected: true,
        adminCorrectedNote:
            'Dikoreksi oleh Admin pada 29 Nov 2026, 10:12. Jurnal terkunci (hanya baca).',
      ),

      // === Jumat, 27 November 2026 (Hari Lalu Terkunci - B1b & C1) ===
      JournalScheduleItem(
        id: 'sch_27_1',
        title: 'Matematika Wajib',
        type: ScheduleType.pelajaran,
        className: 'XI IPA 2',
        date: DateTime(2026, 11, 27),
        startTime: '07:00',
        endTime: '08:30',
        status: JournalStatus.terisi,
        materi: 'Persamaan Linear Dua Variabel',
        deskripsi:
            'Siswa mengerjakan latihan soal substitusi dan eliminasi secara berkelompok. Tugas rumah: halaman 42 nomor 1–5.',
        filledAtTime: '08:25',
        isLocked: true,
      ),
      JournalScheduleItem(
        id: 'sch_27_2',
        title: 'Matematika Wajib',
        type: ScheduleType.pelajaran,
        className: 'XI IPS 1',
        date: DateTime(2026, 11, 27),
        startTime: '09:30',
        endTime: '11:00',
        status: JournalStatus.tidakMengisi,
        materi: '',
        deskripsi: '',
        isLocked: true,
      ),
      JournalScheduleItem(
        id: 'sch_27_3',
        title: 'Class Meeting',
        type: ScheduleType.kegiatan,
        className: 'XI IPA 2',
        date: DateTime(2026, 11, 27),
        startTime: '13:00',
        endTime: '14:30',
        status: JournalStatus.terisi,
        materi: 'Pendampingan lomba cerdas cermat',
        deskripsi:
            'Mendampingi siswa kelas XI IPA 2 mengikuti babak penyisihan cerdas cermat antar kelas di aula.',
        filledAtTime: '14:35',
        isLocked: true,
      ),

      // === Kamis, 26 November 2026 (C1) ===
      JournalScheduleItem(
        id: 'sch_26_1',
        title: 'Matematika Peminatan',
        type: ScheduleType.pelajaran,
        className: 'XII IPA 1',
        date: DateTime(2026, 11, 26),
        startTime: '11:15',
        endTime: '12:45',
        status: JournalStatus.terisi,
        materi: 'Turunan fungsi aljabar dan aplikasi dalam optimasi',
        deskripsi:
            'Menjelaskan aturan rantai turunan fungsi aljabar serta soal cerita nilai maksimum dan minimum.',
        filledAtTime: '12:48',
        isLocked: true,
      ),
    ];

    _notifications = [
      const JournalNotificationItem(
        id: 'notif_1',
        title: 'Jurnal belum diisi',
        subtitle: 'Matematika Wajib · XI IPA 2 · 07:00–08:30',
        isUnread: true,
        isJournalReminder: true,
        scheduleId: 'sch_today_1',
      ),
      const JournalNotificationItem(
        id: 'notif_2',
        title: 'Jurnal belum diisi',
        subtitle: 'Matematika Wajib · X IPA 1 · 09:30–11:00',
        isUnread: true,
        isJournalReminder: true,
        scheduleId: 'sch_today_3',
      ),
      const JournalNotificationItem(
        id: 'notif_3',
        title: 'Jadwal diperbarui',
        subtitle: 'Fisika XI IPA 1 dipindah ke Rabu',
        isUnread: false,
        isJournalReminder: false,
      ),
      const JournalNotificationItem(
        id: 'notif_4',
        title: 'Rekap bulanan siap',
        subtitle: 'Rekap jurnal Oktober sudah dapat diunduh',
        isUnread: false,
        isJournalReminder: false,
      ),
    ];
  }

  /// Items for B1 / B1b schedule view on selected date
  List<JournalScheduleItem> get schedulesForSelectedDate {
    return _schedules
        .where((s) => IndonesianDateFormatter.isSameDay(s.date, _selectedScheduleDate))
        .toList();
  }

  /// Items for 3-status overview page (2969:39604)
  List<JournalScheduleItem> get threeStatusOverviewItems => [
        JournalScheduleItem(
          id: 'overview_terisi',
          title: 'Matematika Wajib',
          type: ScheduleType.pelajaran,
          className: 'X RPL 1',
          date: today,
          startTime: '07:45',
          endTime: '08:30',
          status: JournalStatus.terisi,
          materi: 'Persamaan Linear Dua Variabel',
          deskripsi:
              'Siswa mengerjakan latihan soal substitusi dan eliminasi secara berkelompok.',
          filledAtTime: '08:32',
        ),
        JournalScheduleItem(
          id: 'overview_belum',
          title: 'Fisika',
          type: ScheduleType.pelajaran,
          className: 'X RPL 1',
          date: today,
          startTime: '09:30',
          endTime: '10:15',
          status: JournalStatus.belumDiisi,
        ),
        JournalScheduleItem(
          id: 'overview_tidak',
          title: 'Matematika Wajib',
          type: ScheduleType.pelajaran,
          className: 'X RPL 1',
          date: DateTime(2026, 11, 29),
          startTime: '07:45',
          endTime: '08:30',
          status: JournalStatus.tidakMengisi,
          isLocked: true,
        ),
      ];

  /// Items for Riwayat Jurnal Saya (C1) filtered by month + class + subject
  List<JournalScheduleItem> get filteredHistory {
    final monthItems = _schedules.where((s) {
      final sameMonth = s.date.year == _selectedHistoryMonth.year &&
          s.date.month == _selectedHistoryMonth.month;
      if (!sameMonth) return false;
      // Show entries that are terisi, draft, or tidakMengisi (exclude empty today upcoming)
      if (s.status == JournalStatus.belumDiisi) return false;

      final matchClass = _filter.selectedClass == 'Semua' ||
          s.className == _filter.selectedClass;
      final matchSubject = _filter.selectedSubject == 'Semua' ||
          s.title == _filter.selectedSubject;
      return matchClass && matchSubject;
    }).toList();

    monthItems.sort((a, b) => b.date.compareTo(a.date));
    return monthItems;
  }

  /// Total schedule count shown in Riwayat header subtitle (matches "November 2026 · 18 jadwal")
  int get historyMonthTotalCount {
    if (_selectedHistoryMonth.year == 2026 && _selectedHistoryMonth.month == 11) {
      return 18;
    }
    return filteredHistory.length;
  }

  void setActiveTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    notifyListeners();
  }

  void previousScheduleDate() {
    // Jump neatly between 30 Nov (today) and 27 Nov (Jumat locked day from B1b)
    if (IndonesianDateFormatter.isSameDay(_selectedScheduleDate, DateTime(2026, 11, 30))) {
      _selectedScheduleDate = DateTime(2026, 11, 27);
    } else {
      _selectedScheduleDate =
          _selectedScheduleDate.subtract(const Duration(days: 1));
    }
    notifyListeners();
  }

  void nextScheduleDate() {
    if (IndonesianDateFormatter.isSameDay(_selectedScheduleDate, DateTime(2026, 11, 27))) {
      _selectedScheduleDate = DateTime(2026, 11, 30);
    } else {
      _selectedScheduleDate = _selectedScheduleDate.add(const Duration(days: 1));
    }
    notifyListeners();
  }

  void selectScheduleDate(DateTime date) {
    _selectedScheduleDate = date;
    notifyListeners();
  }

  void previousHistoryMonth() {
    _selectedHistoryMonth = DateTime(
      _selectedHistoryMonth.year,
      _selectedHistoryMonth.month - 1,
      1,
    );
    _historyViewMode = HistoryViewMode.normal;
    notifyListeners();
  }

  void nextHistoryMonth() {
    _selectedHistoryMonth = DateTime(
      _selectedHistoryMonth.year,
      _selectedHistoryMonth.month + 1,
      1,
    );
    _historyViewMode = HistoryViewMode.normal;
    notifyListeners();
  }

  void applyFilter(JournalFilterState newFilter) {
    _filter = newFilter;
    notifyListeners();
  }

  void resetFilter() {
    _filter = const JournalFilterState();
    notifyListeners();
  }

  void setHistoryViewMode(HistoryViewMode mode) {
    _historyViewMode = mode;
    notifyListeners();
  }

  void setSimulateOffline(bool value) {
    _simulateOffline = value;
    notifyListeners();
  }

  JournalScheduleItem? findScheduleById(String id) {
    for (final s in _schedules) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Saves journal entry (either online -> terisi, or offline -> draft)
  JournalScheduleItem saveJournal({
    required String scheduleId,
    required String materi,
    required String deskripsi,
    bool forceOnline = false,
  }) {
    final isOffline = _simulateOffline && !forceOnline;
    final idx = _schedules.indexWhere((s) => s.id == scheduleId);
    final nowTime = '09:12';

    if (idx != -1) {
      final updated = _schedules[idx].copyWith(
        materi: materi.trim(),
        deskripsi: deskripsi.trim(),
        status: isOffline ? JournalStatus.draft : JournalStatus.terisi,
        filledAtTime: _schedules[idx].filledAtTime ?? nowTime,
      );
      _schedules[idx] = updated;

      if (!isOffline) {
        // Mark linked notification as read
        for (int i = 0; i < _notifications.length; i++) {
          if (_notifications[i].scheduleId == scheduleId) {
            _notifications[i] = _notifications[i].copyWith(isUnread: false);
          }
        }
      }
      notifyListeners();
      return updated;
    }

    // Fallback for standalone demo entries not in _schedules
    return JournalScheduleItem(
      id: scheduleId,
      title: 'Matematika Wajib',
      type: ScheduleType.pelajaran,
      className: 'XI IPA 2',
      date: today,
      startTime: '07:00',
      endTime: '08:30',
      status: isOffline ? JournalStatus.draft : JournalStatus.terisi,
      materi: materi.trim(),
      deskripsi: deskripsi.trim(),
      filledAtTime: nowTime,
    );
  }

  void markNotificationRead(String notificationId) {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx != -1 && _notifications[idx].isUnread) {
      _notifications[idx] = _notifications[idx].copyWith(isUnread: false);
      notifyListeners();
    }
  }

  bool hasDataInRange(DateTime start, DateTime end) {
    return _schedules.any((s) {
      if (s.status == JournalStatus.belumDiisi) return false;
      final d = DateTime(s.date.year, s.date.month, s.date.day);
      final sDay = DateTime(start.year, start.month, start.day);
      final eDay = DateTime(end.year, end.month, end.day);
      return !d.isBefore(sDay) && !d.isAfter(eDay);
    });
  }
}
