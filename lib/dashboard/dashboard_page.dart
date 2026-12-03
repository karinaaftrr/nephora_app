import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../pantau_hd/pantau_hd_page.dart';
import '../services/auth_service.dart';
import '../setelan/setelan_page.dart';
import '../shared/hd_monitoring_data.dart';
import '../shared/nephora_ui.dart';

class DashboardPage extends StatefulWidget {
  final VoidCallback? onOpenPantauHd;
  final VoidCallback? onOpenSetelan;

  const DashboardPage({
    super.key,
    this.onOpenPantauHd,
    this.onOpenSetelan,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _displayName = 'Liam';
  List<HdDailyMission> _missions = HdMonitoringStore.defaultMissions;
  bool _hasUnreadNotif = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final profile = await AuthService.getUserProfile();
    final missions = await HdMonitoringStore.loadMissions();
    if (!mounted) return;

    final fullName = (profile['name'] ?? 'Liam').trim();
    final firstName = fullName.isEmpty ? 'Liam' : fullName.split(' ').first;

    setState(() {
      _displayName = firstName;
      _missions = missions;
    });
  }

  Future<void> _toggleMission(String id) async {
    final updated = _missions.map((mission) {
      if (mission.id != id) return mission;
      return mission.copyWith(isCompleted: !mission.isCompleted);
    }).toList();

    setState(() {
      _missions = updated;
    });
    await HdMonitoringStore.saveMissions(updated);
  }

  int get _completedCount => _missions.where((m) => m.isCompleted).length;

  int get _earnedPoints {
    final base = _missions
        .where((m) => m.isCompleted)
        .fold<int>(0, (sum, m) => sum + m.points);
    final bonus = _completedCount == _missions.length ? 150 : 0;
    return 300 + base + bonus;
  }

  double get _monthlyProgress {
    if (_missions.isEmpty) return 0.0;
    return (_completedCount / _missions.length).clamp(0.0, 1.0);
  }

  void _openPantauHd() {
    if (widget.onOpenPantauHd != null) {
      widget.onOpenPantauHd!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PantauHdPage(showBackButton: true),
      ),
    );
  }

  void _openSetelan() {
    if (widget.onOpenSetelan != null) {
      widget.onOpenSetelan!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SetelanPage(showBackButton: true),
      ),
    ).then((_) => _loadDashboardData());
  }

  void _showNotificationSheet() {
    setState(() => _hasUnreadNotif = false);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: NephoraColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Notifikasi Terapi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: NephoraColors.navy,
                  ),
                ),
                const SizedBox(height: 14),
                _NotificationTile(
                  icon: Icons.calendar_month_rounded,
                  title: 'Jadwal HD Berikutnya',
                  subtitle:
                      'Kamis, 20 Agustus 2026 pukul 09.00 WIB di RS Advent Bandar Lampung.',
                  timeLabel: 'Pengingat',
                ),
                const SizedBox(height: 10),
                _NotificationTile(
                  icon: Icons.water_drop_rounded,
                  title: 'Target Cairan Terakhir Tercapai',
                  subtitle:
                      'Hasil pemantauan terakhir menunjukkan tekanan darah stabil 120/78 mmHg.',
                  timeLabel: 'Baru saja',
                ),
                const SizedBox(height: 10),
                _NotificationTile(
                  icon: Icons.stars_rounded,
                  title: 'Bonus Misi Harian',
                  subtitle:
                      'Selesaikan semua misi hari ini untuk meraih bonus +150 Poin Peduli.',
                  timeLabel: 'Hari ini',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showScheduleDetailSheet() {
    const schedule = HdMonitoringStore.nextSchedule;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: NephoraColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Detail Jadwal Hemodialisa',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: NephoraColors.navy,
                  ),
                ),
                const SizedBox(height: 12),
                NephoraCard(
                  backgroundColor: NephoraColors.primarySoft,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ScheduleLine(
                        icon: Icons.calendar_today_rounded,
                        text: schedule.dateLabel,
                        iconColor: NephoraColors.primary,
                        textColor: NephoraColors.navy,
                      ),
                      const SizedBox(height: 8),
                      _ScheduleLine(
                        icon: Icons.location_on_rounded,
                        text: schedule.hospital,
                        iconColor: NephoraColors.primary,
                        textColor: NephoraColors.navy,
                      ),
                      const SizedBox(height: 8),
                      _ScheduleLine(
                        icon: Icons.access_time_filled_rounded,
                        text: '${schedule.timeLabel} (Datang 15 menit lebih awal)',
                        iconColor: NephoraColors.primary,
                        textColor: NephoraColors.navy,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Persiapan Sebelum Sesi HD:',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: NephoraColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '• Bawa kartu identitas & buku catatan kontrol HD.\n'
                  '• Timbang berat badan sebelum tindakan dimulai.\n'
                  '• Jaga asupan cairan sesuai batas anjuran dokter.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.55,
                    color: NephoraColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const schedule = HdMonitoringStore.nextSchedule;
    const summary = HdMonitoringStore.lastSummary;

    return NephoraPageBackground(
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: NephoraColors.primary,
          onRefresh: _loadDashboardData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.paddingOf(context).bottom + 124,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 22),
                _buildScheduleHeroCard(schedule),
                const SizedBox(height: 20),
                const Text(
                  'Ringkasan Terapi Terakhir',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: NephoraColors.navy,
                  ),
                ),
                const SizedBox(height: 10),
                _buildLastTherapySummary(summary),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pantau HD',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: NephoraColors.navy,
                      ),
                    ),
                    GestureDetector(
                      onTap: _openPantauHd,
                      child: const Row(
                        children: [
                          Text(
                            'Detail',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: NephoraColors.primary,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: NephoraColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildPantauHdBanner(summary),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Perkembangan Kebiasaan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: NephoraColors.navy,
                      ),
                    ),
                    NephoraPillBadge(
                      label: '$_earnedPoints Poin Peduli',
                      icon: Icons.star_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildHabitSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: _openSetelan,
          child: Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: NephoraColors.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D0D1B34),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/profile_liam.png',
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.35),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $_displayName! 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: NephoraColors.navy,
                ),
              ),
              const SizedBox(height: 1),
              const Text(
                'Bagaimana kabarmu hari ini?',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: NephoraColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        NephoraCircleButton(
          icon: Icons.notifications_none_rounded,
          showBadge: _hasUnreadNotif,
          tooltip: 'Notifikasi',
          onTap: _showNotificationSheet,
        ),
      ],
    );
  }

  Widget _buildScheduleHeroCard(HdScheduleInfo schedule) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Lapisan kartu tipis di belakang untuk memberi kedalaman seperti referensi UI biru-putih
        Positioned(
          top: -8,
          left: 16,
          right: 16,
          height: 36,
          child: Container(
            decoration: BoxDecoration(
              color: NephoraColors.primaryLight.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                NephoraColors.primary,
                NephoraColors.primaryDeep,
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x330077FF),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Jadwal HD Berikutnya',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      schedule.countdownLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _ScheduleLine(
                icon: Icons.calendar_today_rounded,
                text: schedule.dateLabel,
                iconColor: Colors.white.withValues(alpha: 0.92),
                textColor: Colors.white,
              ),
              const SizedBox(height: 7),
              _ScheduleLine(
                icon: Icons.location_on_rounded,
                text: schedule.hospital,
                iconColor: Colors.white.withValues(alpha: 0.92),
                textColor: Colors.white,
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: _ScheduleLine(
                      icon: Icons.access_time_filled_rounded,
                      text: schedule.timeLabel,
                      iconColor: Colors.white.withValues(alpha: 0.92),
                      textColor: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: _showScheduleDetailSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Persiapan',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: NephoraColors.navy,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.north_east_rounded,
                            size: 13,
                            color: NephoraColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLastTherapySummary(HdLastSessionSummary summary) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: NephoraCard(
              padding: const EdgeInsets.all(14),
              onTap: _openPantauHd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: NephoraColors.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.monitor_weight_outlined,
                          size: 17,
                          color: NephoraColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Berat Badan',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: NephoraColors.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricSubValue(
                          label: 'Pra HD',
                          value: '${summary.preWeightKg.toStringAsFixed(2)} kg',
                        ),
                      ),
                      Expanded(
                        child: _MetricSubValue(
                          label: 'Post HD',
                          value: '${summary.postWeightKg.toStringAsFixed(1)} kg',
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const SizedBox(height: 10),
                  Center(
                    child: NephoraPillBadge(
                      label: '${summary.weightDiffKg.toStringAsFixed(2)} kg',
                      icon: Icons.south_rounded,
                      backgroundColor: NephoraColors.primarySoft,
                      textColor: NephoraColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NephoraCard(
              padding: const EdgeInsets.all(14),
              onTap: _openPantauHd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: NephoraColors.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.favorite_border_rounded,
                          size: 17,
                          color: NephoraColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Tekanan Darah',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: NephoraColors.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricSubValue(
                          label: 'Pra HD',
                          value:
                              '${summary.preSystolic}/${summary.preDiastolic}',
                          unit: 'mmHg',
                        ),
                      ),
                      Expanded(
                        child: _MetricSubValue(
                          label: 'Post HD',
                          value:
                              '${summary.postSystolic}/${summary.postDiastolic}',
                          unit: 'mmHg',
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const SizedBox(height: 10),
                  Center(
                    child: NephoraPillBadge(
                      label: summary.bpStatus,
                      icon: Icons.check_circle_outline_rounded,
                      backgroundColor: NephoraColors.successSoft,
                      textColor: NephoraColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPantauHdBanner(HdLastSessionSummary summary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A66E6),
            NephoraColors.primary,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2B0077FF),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 86,
            height: 92,
            child: Image.asset(
              'assets/images/robot_header.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.aiSummary,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    onTap: _openPantauHd,
                    borderRadius: BorderRadius.circular(999),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Lihat Analisis Lengkap',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: NephoraColors.navy,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: NephoraColors.primary,
                          ),
                        ],
                      ),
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

  Widget _buildHabitSection() {
    final progressPercent = (_monthlyProgress * 100).round();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 10,
            child: NephoraCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Progres Agustus',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: NephoraColors.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 82,
                    height: 82,
                    child: CustomPaint(
                      painter: _RingProgressPainter(
                        progress: _monthlyProgress,
                        trackColor: NephoraColors.primarySoft,
                        progressColor: NephoraColors.primary,
                      ),
                      child: Center(
                        child: Text(
                          '$progressPercent%',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: NephoraColors.navy,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pejuang Kesehatan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: NephoraColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Terus bertumbuh!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: NephoraColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 13,
            child: NephoraCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Misi Hari Ini',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: NephoraColors.navy,
                        ),
                      ),
                      Text(
                        '$_completedCount/${_missions.length} Selesai',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: NephoraColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ..._missions.map((mission) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: InkWell(
                        onTap: () => _toggleMission(mission.id),
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: mission.isCompleted
                                    ? NephoraColors.primary
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: mission.isCompleted
                                      ? NephoraColors.primary
                                      : const Color(0xFFCBD5E1),
                                  width: 1.4,
                                ),
                              ),
                              child: mission.isCompleted
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 13,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                mission.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: mission.isCompleted
                                      ? NephoraColors.navy
                                      : NephoraColors.textMuted,
                                  decoration: mission.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '+${mission.points} p',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: NephoraColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const Spacer(),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _completedCount == _missions.length
                          ? NephoraColors.successSoft
                          : NephoraColors.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _completedCount == _missions.length
                          ? 'Hebat! Bonus +150 poin peduli sudah aktif!'
                          : 'Selesaikan semua hari ini untuk bonus 150 poin peduli!',
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: _completedCount == _missions.length
                            ? NephoraColors.success
                            : NephoraColors.primaryDeep,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color iconColor;
  final Color textColor;

  const _ScheduleLine({
    required this.icon,
    required this.text,
    required this.iconColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricSubValue extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;

  const _MetricSubValue({
    required this.label,
    required this.value,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: NephoraColors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: NephoraColors.navy,
          ),
        ),
        if (unit != null)
          Text(
            unit!,
            style: const TextStyle(
              fontSize: 10,
              color: NephoraColors.textMuted,
            ),
          ),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String timeLabel;

  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.timeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return NephoraCard(
      padding: const EdgeInsets.all(12),
      radius: 16,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: NephoraColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: NephoraColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: NephoraColors.navy,
                        ),
                      ),
                    ),
                    Text(
                      timeLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: NephoraColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: NephoraColors.textMuted,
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

class _RingProgressPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  const _RingProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final progressPaint = Paint()
      ..color = progressColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor;
  }
}
