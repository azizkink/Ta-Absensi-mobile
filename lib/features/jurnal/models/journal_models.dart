enum ScheduleType {
  pelajaran,
  kegiatan,
}

enum JournalStatus {
  belumDiisi,
  terisi,
  tidakMengisi,
  draft,
}

enum JournalAccessBlock {
  none,
  substituteRejected, // A12 · Guru pengganti ditolak
  scheduleNotFound, // A13 · Jadwal tidak ditemukan
  noAccess, // A14 · Tidak punya akses
}

enum ExportPeriodOption {
  bulanIni,
  semesterIni,
  pilihRentang,
}

enum HistoryViewMode {
  normal,
  loading, // C10
  empty, // C8
  error, // C9
}

class JournalScheduleItem {
  final String id;
  final String title;
  final ScheduleType type;
  final String className;
  final DateTime date;
  final String startTime;
  final String endTime;
  final JournalStatus status;
  final String materi;
  final String deskripsi;
  final String? filledAtTime;
  final bool isLocked;
  final bool isTeacherAbsent; // A9 · Guru tidak hadir (tanpa hambatan)
  final bool isAdminCorrected; // Detail · Dikoreksi oleh Admin (read-only)
  final String? adminCorrectedNote;
  final JournalAccessBlock accessBlock;

  const JournalScheduleItem({
    required this.id,
    required this.title,
    required this.type,
    required this.className,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.materi = '',
    this.deskripsi = '',
    this.filledAtTime,
    this.isLocked = false,
    this.isTeacherAbsent = false,
    this.isAdminCorrected = false,
    this.adminCorrectedNote,
    this.accessBlock = JournalAccessBlock.none,
  });

  String get timeRange => '$startTime–$endTime';

  JournalScheduleItem copyWith({
    String? title,
    ScheduleType? type,
    String? className,
    DateTime? date,
    String? startTime,
    String? endTime,
    JournalStatus? status,
    String? materi,
    String? deskripsi,
    String? filledAtTime,
    bool? isLocked,
    bool? isTeacherAbsent,
    bool? isAdminCorrected,
    String? adminCorrectedNote,
    JournalAccessBlock? accessBlock,
  }) {
    return JournalScheduleItem(
      id: id,
      title: title ?? this.title,
      type: type ?? this.type,
      className: className ?? this.className,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      materi: materi ?? this.materi,
      deskripsi: deskripsi ?? this.deskripsi,
      filledAtTime: filledAtTime ?? this.filledAtTime,
      isLocked: isLocked ?? this.isLocked,
      isTeacherAbsent: isTeacherAbsent ?? this.isTeacherAbsent,
      isAdminCorrected: isAdminCorrected ?? this.isAdminCorrected,
      adminCorrectedNote: adminCorrectedNote ?? this.adminCorrectedNote,
      accessBlock: accessBlock ?? this.accessBlock,
    );
  }
}

class JournalNotificationItem {
  final String id;
  final String title;
  final String subtitle;
  final bool isUnread;
  final bool isJournalReminder;
  final String? scheduleId;

  const JournalNotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.isUnread,
    required this.isJournalReminder,
    this.scheduleId,
  });

  JournalNotificationItem copyWith({
    bool? isUnread,
  }) {
    return JournalNotificationItem(
      id: id,
      title: title,
      subtitle: subtitle,
      isUnread: isUnread ?? this.isUnread,
      isJournalReminder: isJournalReminder,
      scheduleId: scheduleId,
    );
  }
}

class JournalFilterState {
  final String selectedClass;
  final String selectedSubject;

  const JournalFilterState({
    this.selectedClass = 'Semua',
    this.selectedSubject = 'Semua',
  });

  bool get isActive =>
      selectedClass != 'Semua' || selectedSubject != 'Semua';

  JournalFilterState copyWith({
    String? selectedClass,
    String? selectedSubject,
  }) {
    return JournalFilterState(
      selectedClass: selectedClass ?? this.selectedClass,
      selectedSubject: selectedSubject ?? this.selectedSubject,
    );
  }
}

class IndonesianDateFormatter {
  IndonesianDateFormatter._();

  static const List<String> _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _shortDays = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String fullDate(DateTime date) {
    final dayName = _days[date.weekday - 1];
    final monthName = _months[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static String shortFullDate(DateTime date) {
    final dayName = _days[date.weekday - 1];
    final monthName = _shortMonths[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static String dayMonthYear(DateTime date) {
    final monthName = _months[date.month - 1];
    return '${date.day} $monthName ${date.year}';
  }

  static String shortDayMonthYear(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final monthName = _shortMonths[date.month - 1];
    return '$dd $monthName ${date.year}';
  }

  static String monthYear(DateTime date) {
    return '${_months[date.month - 1]} ${date.year}';
  }

  static String dayMonthShort(DateTime date) {
    return '${date.day} ${_shortMonths[date.month - 1]}';
  }

  static String shortWeekday(DateTime date) {
    return _shortDays[date.weekday - 1];
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
