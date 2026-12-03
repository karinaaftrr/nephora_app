import 'package:shared_preferences/shared_preferences.dart';

class HdDailyMission {
  final String id;
  final String title;
  final int points;
  final bool isCompleted;

  const HdDailyMission({
    required this.id,
    required this.title,
    required this.points,
    required this.isCompleted,
  });

  HdDailyMission copyWith({bool? isCompleted}) {
    return HdDailyMission(
      id: id,
      title: title,
      points: points,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class HdScheduleInfo {
  final String dateLabel;
  final String hospital;
  final String timeLabel;
  final String countdownLabel;

  const HdScheduleInfo({
    required this.dateLabel,
    required this.hospital,
    required this.timeLabel,
    required this.countdownLabel,
  });
}

class HdLastSessionSummary {
  final double preWeightKg;
  final double postWeightKg;
  final int preSystolic;
  final int preDiastolic;
  final int postSystolic;
  final int postDiastolic;
  final String bpStatus;
  final String durationLabel;
  final double fluidRemovedLiters;
  final double fluidTargetLiters;
  final String aiSummary;

  const HdLastSessionSummary({
    required this.preWeightKg,
    required this.postWeightKg,
    required this.preSystolic,
    required this.preDiastolic,
    required this.postSystolic,
    required this.postDiastolic,
    required this.bpStatus,
    required this.durationLabel,
    required this.fluidRemovedLiters,
    required this.fluidTargetLiters,
    required this.aiSummary,
  });

  double get weightDiffKg => preWeightKg - postWeightKg;

  int get fluidPercent =>
      ((fluidRemovedLiters / fluidTargetLiters) * 100).round().clamp(0, 100);
}

class HdChartPoint {
  final String label;
  final double systolic;
  final double diastolic;
  final double postWeightKg;
  final double fluidLiters;

  const HdChartPoint({
    required this.label,
    required this.systolic,
    required this.diastolic,
    required this.postWeightKg,
    required this.fluidLiters,
  });
}

class HdMonthlyAnalysis {
  final String year;
  final String month;
  final bool hasData;
  final bool isStable;
  final String statusHighlight;
  final String summaryPrefix;
  final List<HdChartPoint> points;
  final List<String> supportingFactors;
  final List<String> inhibitingFactors;
  final List<String> attentionFactors;

  const HdMonthlyAnalysis({
    required this.year,
    required this.month,
    this.hasData = true,
    required this.isStable,
    required this.statusHighlight,
    required this.summaryPrefix,
    required this.points,
    required this.supportingFactors,
    required this.inhibitingFactors,
    required this.attentionFactors,
  });
}

class HdSettingsPreferences {
  final bool reminderJadwalHd;
  final bool reminderCairan;
  final bool notifikasiMisi;

  const HdSettingsPreferences({
    this.reminderJadwalHd = true,
    this.reminderCairan = true,
    this.notifikasiMisi = true,
  });
}

class HdMonitoringStore {
  static const String _keyCompletedMissions = 'tiwi_completed_missions';
  static const String _keyReminderJadwal = 'tiwi_reminder_jadwal_hd';
  static const String _keyReminderCairan = 'tiwi_reminder_cairan';
  static const String _keyNotifMisi = 'tiwi_notif_misi';

  static const List<String> availableYears = ['2026', '2025'];
  static const List<String> availableMonths = [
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

  static const HdScheduleInfo nextSchedule = HdScheduleInfo(
    dateLabel: 'Kamis, 20 Agustus 2026',
    hospital: 'RS Advent Bandar Lampung',
    timeLabel: '09.00 WIB',
    countdownLabel: 'Terjadwal',
  );

  static const HdLastSessionSummary lastSummary = HdLastSessionSummary(
    preWeightKg: 60.78,
    postWeightKg: 58.20,
    preSystolic: 128,
    preDiastolic: 82,
    postSystolic: 120,
    postDiastolic: 78,
    bpStatus: 'Stabil',
    durationLabel: '4 Jam 00 Menit',
    fluidRemovedLiters: 2.4,
    fluidTargetLiters: 2.5,
    aiSummary:
        'Kondisi selama terapi terakhirmu menunjukkan hasil yang baik dan target cairan tercapai.',
  );

  static const List<HdDailyMission> defaultMissions = [
    HdDailyMission(
      id: 'ontime_hd',
      title: 'Datang tepat waktu HD',
      points: 100,
      isCompleted: true,
    ),
    HdDailyMission(
      id: 'log_weight',
      title: 'Catat berat badan',
      points: 20,
      isCompleted: true,
    ),
    HdDailyMission(
      id: 'log_bp',
      title: 'Catat tekanan darah',
      points: 20,
      isCompleted: false,
    ),
    HdDailyMission(
      id: 'fluid_target',
      title: 'Minum sesuai target cairan',
      points: 20,
      isCompleted: false,
    ),
  ];

  static HdMonthlyAnalysis getMonthlyAnalysis({
    required String year,
    required String month,
  }) {
    if (month == 'Desember' && year == '2026') {
      return const HdMonthlyAnalysis(
        year: '2026',
        month: 'Desember',
        hasData: false,
        isStable: true,
        statusHighlight: '',
        summaryPrefix: '',
        points: [],
        supportingFactors: [],
        inhibitingFactors: [],
        attentionFactors: [],
      );
    }

    final monthIndex = availableMonths.indexOf(month);
    final isFeb = month == 'Februari' && year == '2026';
    final isAgustus = month == 'Agustus' && year == '2026';

    if (isFeb) {
      return const HdMonthlyAnalysis(
        year: '2026',
        month: 'Februari',
        isStable: false,
        statusHighlight: 'tidak stabil',
        summaryPrefix:
            'Selama bulan ini, AI menganalisis data hemodialisis yang telah tercatat dan menunjukkan bahwa kondisi pasien relatif ',
        points: [
          HdChartPoint(label: '4', systolic: 118, diastolic: 78, postWeightKg: 59.1, fluidLiters: 2.2),
          HdChartPoint(label: '8', systolic: 150, diastolic: 90, postWeightKg: 59.4, fluidLiters: 2.7),
          HdChartPoint(label: '11', systolic: 130, diastolic: 79, postWeightKg: 58.9, fluidLiters: 2.4),
          HdChartPoint(label: '15', systolic: 130, diastolic: 88, postWeightKg: 59.0, fluidLiters: 2.5),
          HdChartPoint(label: '18', systolic: 150, diastolic: 80, postWeightKg: 59.2, fluidLiters: 2.6),
          HdChartPoint(label: '22', systolic: 130, diastolic: 96, postWeightKg: 58.8, fluidLiters: 2.5),
          HdChartPoint(label: '25', systolic: 162, diastolic: 108, postWeightKg: 59.3, fluidLiters: 2.8),
        ],
        supportingFactors: [
          'Seluruh sesi hemodialisis terlaksana sesuai jadwal',
          'Berat badan antar sesi HD berada dalam rentang stabil',
          'Pencatatan tekanan darah rutin dilakukan sebelum terapi',
        ],
        inhibitingFactors: [
          'Kenaikan berat badan sebelum HD pada beberapa sesi melebihi target',
          'Asupan cairan masih perlu dikontrol dengan lebih baik',
          'Tekanan darah belum konsisten pada setiap sesi terapi',
        ],
        attentionFactors: [
          'Tetap menjalani hemodialisis sesuai jadwal yang ditentukan',
          'Lakukan pemeriksaan laboratorium sesuai jadwal kontrol',
          'Konsultasikan perubahan kondisi atau keluhan kepada dokter',
        ],
      );
    }

    if (isAgustus) {
      return const HdMonthlyAnalysis(
        year: '2026',
        month: 'Agustus',
        isStable: true,
        statusHighlight: 'stabil',
        summaryPrefix:
            'Selama bulan ini, AI menganalisis data hemodialisis yang telah tercatat dan menunjukkan bahwa kondisi pasien relatif ',
        points: [
          HdChartPoint(label: '1', systolic: 136, diastolic: 86, postWeightKg: 58.9, fluidLiters: 2.3),
          HdChartPoint(label: '5', systolic: 132, diastolic: 84, postWeightKg: 58.6, fluidLiters: 2.4),
          HdChartPoint(label: '8', systolic: 130, diastolic: 82, postWeightKg: 58.5, fluidLiters: 2.2),
          HdChartPoint(label: '12', systolic: 126, diastolic: 80, postWeightKg: 58.4, fluidLiters: 2.5),
          HdChartPoint(label: '15', systolic: 124, diastolic: 80, postWeightKg: 58.3, fluidLiters: 2.4),
          HdChartPoint(label: '19', systolic: 122, diastolic: 78, postWeightKg: 58.2, fluidLiters: 2.4),
          HdChartPoint(label: '22', systolic: 125, diastolic: 80, postWeightKg: 58.3, fluidLiters: 2.3),
        ],
        supportingFactors: [
          'Seluruh sesi hemodialisis terlaksana sesuai jadwal',
          'Berat badan antar sesi HD berada dalam rentang stabil',
          'Tekanan darah menunjukkan pola yang relatif terkontrol',
        ],
        inhibitingFactors: [
          'Asupan cairan mendekati batas target pada akhir pekan',
          'Perlu menjaga konsistensi pencatatan tekanan darah harian',
          'Hindari makanan tinggi natrium di antara jadwal HD',
        ],
        attentionFactors: [
          'Tetap menjalani hemodialisis sesuai jadwal yang ditentukan',
          'Lakukan pemeriksaan laboratorium sesuai jadwal kontrol',
          'Konsultasikan perubahan kondisi atau keluhan kepada dokter',
        ],
      );
    }

    // Variasi data realistis untuk pilihan bulan/tahun lainnya
    final baseSys = (year == '2025' ? 138.0 : 128.0) - (monthIndex % 3) * 2;
    final baseDia = (year == '2025' ? 86.0 : 80.0);
    final unstable = monthIndex % 4 == 1;

    final points = [
      HdChartPoint(
        label: '4',
        systolic: baseSys + 4,
        diastolic: baseDia + 2,
        postWeightKg: 58.7,
        fluidLiters: 2.4,
      ),
      HdChartPoint(
        label: '8',
        systolic: baseSys + (unstable ? 14 : 2),
        diastolic: baseDia + (unstable ? 8 : 0),
        postWeightKg: 58.6,
        fluidLiters: 2.5,
      ),
      HdChartPoint(
        label: '11',
        systolic: baseSys - 2,
        diastolic: baseDia - 1,
        postWeightKg: 58.5,
        fluidLiters: 2.3,
      ),
      HdChartPoint(
        label: '15',
        systolic: baseSys,
        diastolic: baseDia + (unstable ? 6 : 0),
        postWeightKg: 58.4,
        fluidLiters: 2.4,
      ),
      HdChartPoint(
        label: '18',
        systolic: baseSys + (unstable ? 12 : -2),
        diastolic: baseDia,
        postWeightKg: 58.4,
        fluidLiters: 2.5,
      ),
      HdChartPoint(
        label: '22',
        systolic: baseSys - 4,
        diastolic: baseDia - 2,
        postWeightKg: 58.3,
        fluidLiters: 2.4,
      ),
      HdChartPoint(
        label: '25',
        systolic: baseSys + (unstable ? 16 : -4),
        diastolic: baseDia + (unstable ? 10 : -2),
        postWeightKg: 58.2,
        fluidLiters: 2.4,
      ),
    ];

    return HdMonthlyAnalysis(
      year: year,
      month: month,
      isStable: !unstable,
      statusHighlight: unstable ? 'perlu perhatian' : 'stabil',
      summaryPrefix:
          'Selama bulan ini, AI menganalisis data hemodialisis yang telah tercatat dan menunjukkan bahwa kondisi pasien relatif ',
      points: points,
      supportingFactors: const [
        'Seluruh sesi hemodialisis terlaksana sesuai jadwal',
        'Berat badan antar sesi HD berada dalam rentang stabil',
        'Tekanan darah menunjukkan pola yang relatif terkontrol',
      ],
      inhibitingFactors: unstable
          ? const [
              'Kenaikan berat badan sebelum HD pada beberapa sesi melebihi target',
              'Asupan cairan masih perlu dikontrol dengan lebih baik',
              'Tekanan darah belum konsisten pada setiap sesi terapi',
            ]
          : const [
              'Asupan cairan harian sesekali mendekati batas anjuran',
              'Jaga keteraturan jam istirahat sebelum sesi terapi',
              'Catat berat badan dan tekanan darah secara rutin',
            ],
      attentionFactors: const [
        'Tetap menjalani hemodialisis sesuai jadwal yang ditentukan',
        'Lakukan pemeriksaan laboratorium sesuai jadwal kontrol',
        'Konsultasikan perubahan kondisi atau keluhan kepada dokter',
      ],
    );
  }

  static Future<List<HdDailyMission>> loadMissions() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIds = prefs.getStringList(_keyCompletedMissions);
    if (savedIds == null) {
      return defaultMissions;
    }
    return defaultMissions
        .map((m) => m.copyWith(isCompleted: savedIds.contains(m.id)))
        .toList();
  }

  static Future<void> saveMissions(List<HdDailyMission> missions) async {
    final prefs = await SharedPreferences.getInstance();
    final completedIds =
        missions.where((m) => m.isCompleted).map((m) => m.id).toList();
    await prefs.setStringList(_keyCompletedMissions, completedIds);
  }

  static Future<HdSettingsPreferences> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return HdSettingsPreferences(
      reminderJadwalHd: prefs.getBool(_keyReminderJadwal) ?? true,
      reminderCairan: prefs.getBool(_keyReminderCairan) ?? true,
      notifikasiMisi: prefs.getBool(_keyNotifMisi) ?? true,
    );
  }

  static Future<void> saveSettings(HdSettingsPreferences settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyReminderJadwal, settings.reminderJadwalHd);
    await prefs.setBool(_keyReminderCairan, settings.reminderCairan);
    await prefs.setBool(_keyNotifMisi, settings.notifikasiMisi);
  }
}
