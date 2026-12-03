import 'package:flutter/material.dart';

import '../shared/hd_monitoring_data.dart';
import '../shared/nephora_ui.dart';

class RiwayatHdPage extends StatefulWidget {
  final VoidCallback? onBack;

  const RiwayatHdPage({super.key, this.onBack});

  @override
  State<RiwayatHdPage> createState() => _RiwayatHdPageState();
}

class _RiwayatHdPageState extends State<RiwayatHdPage> {
  String _selectedYear = '2026';
  String _selectedMonth = 'Januari';

  static const Map<String, List<int>> _sessionDays2026 = {
    'Januari': [29, 26, 22, 19, 15, 12, 8, 5, 1],
    'Februari': [26, 23, 19, 16, 12, 9, 5, 2],
    'Maret': [30, 26, 23, 19, 16, 12, 9, 5, 2],
    'April': [27, 23, 20, 16, 13, 9, 6, 2, 1],
    'Mei': [28, 25, 21, 18, 14, 11, 7, 4, 1],
    'Juni': [25, 22, 18, 15, 11, 8, 5, 3, 1],
    'Juli': [27, 23, 20, 16, 13, 9, 6, 3, 1],
    'Agustus': [31, 27, 24, 20, 17, 13, 10, 6, 3],
    'September': [28, 25, 21, 18, 14, 11, 7, 4, 1],
    'Oktober': [30, 27, 23, 20, 16, 13, 9, 6, 2],
    'November': [28, 25, 21, 18, 14, 11, 7, 4, 1],
    'Desember': [],
  };

  List<_HdHistorySession> get _sessions {
    final year = int.parse(_selectedYear);
    final monthIndex = HdMonitoringStore.availableMonths.indexOf(
      _selectedMonth,
    );
    final days = _daysForMonth(year, monthIndex);
    final sessionsBeforeMonth = List.generate(
      monthIndex,
      (index) => _daysForMonth(year, index).length,
    ).fold<int>(0, (total, count) => total + count);

    return _buildSessions(
      days,
      firstSessionNumber: sessionsBeforeMonth + days.length,
    );
  }

  List<int> _daysForMonth(int year, int monthIndex) {
    final month = HdMonitoringStore.availableMonths[monthIndex];
    if (year == 2026) return _sessionDays2026[month]!;

    final daysInMonth = DateTime(year, monthIndex + 2, 0).day;
    final dayShift = (monthIndex * 2) % 4;
    return List.generate(9, (index) {
      final dayOffset = index * 3 + index ~/ 2;
      return daysInMonth - dayShift - dayOffset;
    }).where((day) => day > 0).toList();
  }

  List<_HdHistorySession> _buildSessions(
    List<int> days, {
    required int firstSessionNumber,
  }) {
    const durations = [300, 290, 295, 240, 300, 265, 240, 250, 245];
    const fluids = [25, 24, 24, 22, 25, 23, 22, 24, 23];

    return List.generate(days.length, (index) {
      return _HdHistorySession(
        day: days[index],
        sessionNumber: firstSessionNumber - index,
        durationMinutes: durations[index],
        fluidTenths: fluids[index],
        machineNumber: index == 4 ? 4 : 5,
      );
    });
  }

  double get _averageDurationHours {
    if (_sessions.isEmpty) return 0;
    final totalMinutes = _sessions.fold<int>(
      0,
      (total, session) => total + session.durationMinutes,
    );
    return totalMinutes / _sessions.length / 60;
  }

  @override
  Widget build(BuildContext context) {
    final sessions = _sessions;
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 112;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22, 4, 22, bottomPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              const SizedBox(height: 10),
              _buildPeriodDropdowns(),
              const SizedBox(height: 14),
              _buildMonthlySummary(sessions),
              if (sessions.isEmpty)
                _buildEmptyState()
              else ...[
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.only(left: 2, bottom: 10),
                  child: Text(
                    'Aktivitas Terakhir',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: NephoraColors.navy,
                    ),
                  ),
                ),
                ...sessions.map(
                  (session) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: _HistorySessionCard(
                      session: session,
                      month: _selectedMonth,
                      year: _selectedYear,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 46,
      child: Row(
        children: [
          SizedBox(
            width: 42,
            height: 42,
            child: IconButton(
              tooltip: 'Kembali',
              onPressed: widget.onBack ?? () => Navigator.maybePop(context),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: NephoraColors.navy,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              'Riwayat HD',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: NephoraColors.navy,
              ),
            ),
          ),
          const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildPeriodDropdowns() {
    return Row(
      children: [
        Expanded(
          child: NephoraPeriodDropdown(
            value: _selectedYear,
            items: HdMonitoringStore.availableYears,
            onChanged: (value) {
              if (value != null) setState(() => _selectedYear = value);
            },
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: NephoraPeriodDropdown(
            value: _selectedMonth,
            items: HdMonitoringStore.availableMonths,
            onChanged: (value) {
              if (value != null) setState(() => _selectedMonth = value);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 118),
      child: Column(
        children: [
          Image.asset(
            'assets/images/robot_tidaktersedia.png',
            width: 155,
            height: 170,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 10),
          const Text(
            'Data Belum Lengkap',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: NephoraColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Beberapa data pemantauan bulan\nini belum tersedia.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              fontStyle: FontStyle.italic,
              color: NephoraColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlySummary(List<_HdHistorySession> sessions) {
    return Container(
      height: 112,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [NephoraColors.primaryDeep, NephoraColors.primary],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x260077FF),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryValue(
              title: 'Total Sesi Bulan Ini',
              value: '${sessions.length}',
              unit: 'Sesi',
            ),
          ),
          Container(
            width: 1,
            height: 72,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: Colors.white.withValues(alpha: 0.55),
          ),
          Expanded(
            child: _SummaryValue(
              title: 'Rata-rata Durasi',
              value: sessions.isEmpty
                  ? '0'
                  : _averageDurationHours.toStringAsFixed(1),
              unit: 'Jam',
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  final String title;
  final String value;
  final String unit;

  const _SummaryValue({
    required this.title,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            maxLines: 1,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1,
              ),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                unit,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HistorySessionCard extends StatelessWidget {
  final _HdHistorySession session;
  final String month;
  final String year;

  const _HistorySessionCard({
    required this.session,
    required this.month,
    required this.year,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E5E9)),
      ),
      child: Row(
        children: [
          Container(
            width: 82,
            height: double.infinity,
            color: NephoraColors.primary.withValues(alpha: 0.16),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${session.day}', style: _dateStyle),
                Text(month, style: _dateStyle),
                Text(year, style: _dateStyle),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'HD #${session.sessionNumber.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: NephoraColors.primaryDeep,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _SessionDetail(
                          icon: Icons.schedule_rounded,
                          label: session.durationLabel,
                        ),
                      ),
                      Expanded(
                        child: _SessionDetail(
                          icon: Icons.water_drop_outlined,
                          label: '${session.fluidLiters} L',
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: _SessionDetail(
                          icon: Icons.medical_services_outlined,
                          label: session.machineLabel,
                        ),
                      ),
                    ],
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

const _dateStyle = TextStyle(
  fontSize: 12,
  height: 1.45,
  fontWeight: FontWeight.w500,
  color: NephoraColors.primaryDeep,
);

class _SessionDetail extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SessionDetail({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 12, color: NephoraColors.textMuted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: NephoraColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _HdHistorySession {
  final int day;
  final int sessionNumber;
  final int durationMinutes;
  final int fluidTenths;
  final int machineNumber;

  const _HdHistorySession({
    required this.day,
    required this.sessionNumber,
    required this.durationMinutes,
    required this.fluidTenths,
    required this.machineNumber,
  });

  String get durationLabel {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    return '${hours}j ${minutes.toString().padLeft(2, '0')}m';
  }

  String get fluidLiters => (fluidTenths / 10).toStringAsFixed(1);

  String get machineLabel =>
      'Mesin ${machineNumber.toString().padLeft(2, '0')}';
}
