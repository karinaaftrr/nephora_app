import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../shared/hd_monitoring_data.dart';
import '../shared/nephora_ui.dart';

enum _ChartMetric { bloodPressure, weight, fluid }

class PantauHdPage extends StatefulWidget {
  final bool showBackButton;
  final VoidCallback? onBack;

  const PantauHdPage({
    super.key,
    this.showBackButton = false,
    this.onBack,
  });

  @override
  State<PantauHdPage> createState() => _PantauHdPageState();
}

class _PantauHdPageState extends State<PantauHdPage> {
  String _firstName = 'Liam';
  String _selectedYear = '2026';
  String _selectedMonth = 'Februari';
  _ChartMetric _selectedMetric = _ChartMetric.bloodPressure;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final profile = await AuthService.getUserProfile();
    if (!mounted) return;
    final fullName = (profile['name'] ?? 'Liam').trim();
    setState(() {
      _firstName = fullName.isEmpty ? 'Liam' : fullName.split(' ').first;
    });
  }

  HdMonthlyAnalysis get _analysis => HdMonitoringStore.getMonthlyAnalysis(
        year: _selectedYear,
        month: _selectedMonth,
      );

  @override
  Widget build(BuildContext context) {
    final canPop = widget.showBackButton || Navigator.canPop(context);
    final analysis = _analysis;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomPadding = canPop ? (bottomInset + 28) : (bottomInset + 124);

    return Scaffold(
      backgroundColor: NephoraColors.background,
      body: NephoraPageBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(top: 12, bottom: bottomPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NephoraHeaderBar(
                        title: 'PantauHD',
                        showBackButton: canPop,
                        onBack: widget.onBack,
                      ),
                      const SizedBox(height: 14),
                      _buildAiBanner(),
                      const SizedBox(height: 14),
                      _buildPeriodDropdownRow(),
                      if (analysis.hasData) ...[
                        const SizedBox(height: 14),
                        _buildChartCard(analysis),
                        const SizedBox(height: 14),
                        _buildAiSummaryCard(analysis),
                      ] else ...[
                        const SizedBox(height: 36),
                        _buildUnavailableState(),
                      ],
                    ],
                  ),
                ),
                if (analysis.hasData) ...[
                  const SizedBox(height: 14),
                  _buildFactorCarousel(analysis),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnavailableState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Image.asset(
            'assets/images/robot_tidaktersedia.png',
            width: 155,
            height: 155,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 18),
          const Text(
            'Data Belum Lengkap',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: NephoraColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Beberapa data pemantauan bulan\nini belum tersedia.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              fontStyle: FontStyle.italic,
              color: NephoraColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiBanner() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            NephoraColors.primary,
            NephoraColors.primaryDeep,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x260077FF),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -18,
            right: 84,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -24,
            right: -12,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 18, 14),
            child: Row(
              children: [
                SizedBox(
                  width: 84,
                  height: 74,
                  child: Image.asset(
                    'assets/images/robot_header.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Halo, $_firstName! 👋',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Aku sudah menganalisis catatan hemodialisis kamu untuk periode yang dipilih',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.45,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodDropdownRow() {
    return Row(
      children: [
        Expanded(
          child: _PeriodPillDropdown(
            value: _selectedYear,
            items: HdMonitoringStore.availableYears,
            onChanged: (value) {
              if (value != null) setState(() => _selectedYear = value);
            },
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _PeriodPillDropdown(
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

  Widget _buildChartCard(HdMonthlyAnalysis analysis) {
    final chartTitle = switch (_selectedMetric) {
      _ChartMetric.bloodPressure => 'Tekanan Darah (mmHg)',
      _ChartMetric.weight => 'Berat Badan Post HD (kg)',
      _ChartMetric.fluid => 'Target Cairan UFG (Liter)',
    };

    return NephoraCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  chartTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: NephoraColors.navy,
                  ),
                ),
              ),
              if (_selectedMetric == _ChartMetric.bloodPressure)
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LegendItem(
                      color: NephoraColors.primary,
                      label: 'Sistolik',
                    ),
                    SizedBox(height: 3),
                    _LegendItem(
                      color: NephoraColors.danger,
                      label: 'Diastolik',
                    ),
                  ],
                )
              else
                _LegendItem(
                  color: NephoraColors.primary,
                  label: _selectedMetric == _ChartMetric.weight
                      ? 'Post HD'
                      : 'UFG (L)',
                ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _MetricTabChip(
                  label: 'Tekanan Darah',
                  isSelected: _selectedMetric == _ChartMetric.bloodPressure,
                  onTap: () => setState(
                    () => _selectedMetric = _ChartMetric.bloodPressure,
                  ),
                ),
                const SizedBox(width: 8),
                _MetricTabChip(
                  label: 'Berat Badan',
                  isSelected: _selectedMetric == _ChartMetric.weight,
                  onTap: () =>
                      setState(() => _selectedMetric = _ChartMetric.weight),
                ),
                const SizedBox(width: 8),
                _MetricTabChip(
                  label: 'Target Cairan',
                  isSelected: _selectedMetric == _ChartMetric.fluid,
                  onTap: () =>
                      setState(() => _selectedMetric = _ChartMetric.fluid),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 185,
            width: double.infinity,
            child: CustomPaint(
              painter: _HdTrendChartPainter(
                points: analysis.points,
                metric: _selectedMetric,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'Bulan $_selectedMonth $_selectedYear',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: NephoraColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiSummaryCard(HdMonthlyAnalysis analysis) {
    final highlightColor =
        analysis.isStable ? NephoraColors.primary : NephoraColors.danger;

    return NephoraCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Ringkasan AI',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: NephoraColors.navy,
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                height: 1.55,
                color: NephoraColors.textPrimary,
              ),
              children: [
                TextSpan(text: analysis.summaryPrefix),
                TextSpan(
                  text: analysis.statusHighlight,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: highlightColor,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }

  Widget _buildFactorCarousel(HdMonthlyAnalysis analysis) {
    final cards = [
      _FactorCard(
        title: 'Faktor Pendukung',
        items: analysis.supportingFactors,
        useCheckIcon: true,
        mascotAsset: 'assets/images/robot_pendukung.png',
        gradientColors: const [
          NephoraColors.primary,
          NephoraColors.primaryDeep,
        ],
      ),
      _FactorCard(
        title: 'Faktor Penghambat',
        items: analysis.inhibitingFactors,
        useCheckIcon: false,
        mascotAsset: 'assets/images/robot_penghambat.png',
        gradientColors: const [
          Color(0xFF1D7AFC),
          Color(0xFF0A4EC4),
        ],
      ),
      _FactorCard(
        title: 'Perlu Diperhatikan',
        items: analysis.attentionFactors,
        useCheckIcon: false,
        mascotAsset: 'assets/images/robot_perhatikan.png',
        gradientColors: const [
          Color(0xFF1E3A8A),
          NephoraColors.navy,
        ],
      ),
    ];

    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
        },
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cards[0],
              const SizedBox(width: 12),
              cards[1],
              const SizedBox(width: 12),
              cards[2],
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodPillDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _PeriodPillDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: NephoraColors.primarySoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: NephoraColors.primary.withValues(alpha: 0.16),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(16),
          dropdownColor: Colors.white,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: NephoraColors.primaryDeep,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: NephoraColors.navy,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _FactorCard extends StatelessWidget {
  final String title;
  final List<String> items;
  final bool useCheckIcon;
  final String mascotAsset;
  final List<Color> gradientColors;

  const _FactorCard({
    required this.title,
    required this.items,
    required this.useCheckIcon,
    required this.mascotAsset,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardWidth = (screenWidth - 60).clamp(276.0, 340.0);

    return Container(
      width: cardWidth,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x200077FF),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 2,
            top: 16,
            bottom: 16,
            child: Center(
              child: Image.asset(
                mascotAsset,
                width: 78,
                height: 78,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 80),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                ...items.map((text) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: useCheckIcon ? 2 : 5),
                          child: useCheckIcon
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: Colors.white,
                                )
                              : const Icon(
                                  Icons.circle,
                                  size: 6,
                                  color: Colors.white,
                                ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            text,
                            textAlign: TextAlign.justify,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.38,
                              color: Colors.white.withValues(alpha: 0.95),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTabChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MetricTabChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? NephoraColors.primary : NephoraColors.primarySoft,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : NephoraColors.navy,
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 2.5,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: NephoraColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _HdTrendChartPainter extends CustomPainter {
  final List<HdChartPoint> points;
  final _ChartMetric metric;

  const _HdTrendChartPainter({
    required this.points,
    required this.metric,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const leftPad = 32.0;
    const rightPad = 10.0;
    const topPad = 8.0;
    const bottomPad = 24.0;

    final chartWidth = size.width - leftPad - rightPad;
    final chartHeight = size.height - topPad - bottomPad;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    final double minVal;
    final double maxVal;
    final List<double> yTicks;

    switch (metric) {
      case _ChartMetric.bloodPressure:
        minVal = 0;
        maxVal = 180;
        yTicks = const [0, 30, 60, 90, 120, 150, 180];
      case _ChartMetric.weight:
        minVal = 56;
        maxVal = 62;
        yTicks = const [56, 58, 60, 62];
      case _ChartMetric.fluid:
        minVal = 1.5;
        maxVal = 3.5;
        yTicks = const [1.5, 2.0, 2.5, 3.0];
    }

    final gridPaint = Paint()
      ..color = NephoraColors.border
      ..strokeWidth = 1;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    double yForValue(double v) {
      final norm = ((v - minVal) / (maxVal - minVal)).clamp(0.0, 1.0);
      return topPad + chartHeight * (1 - norm);
    }

    for (final tick in yTicks) {
      final y = yForValue(tick);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartWidth, y),
        gridPaint,
      );

      final label = metric == _ChartMetric.bloodPressure
          ? tick.toInt().toString()
          : tick.toStringAsFixed(1);
      textPainter.text = TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 10,
          color: NephoraColors.textMuted,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(leftPad - textPainter.width - 6, y - textPainter.height / 2),
      );
    }

    final stepX = points.length > 1 ? chartWidth / (points.length - 1) : 0.0;

    for (var i = 0; i < points.length; i++) {
      final x = leftPad + stepX * i;
      textPainter.text = TextSpan(
        text: points[i].label,
        style: const TextStyle(
          fontSize: 10,
          color: NephoraColors.textMuted,
        ),
      );
      textPainter.layout();
      final clampedX = math.max(
        leftPad,
        math.min(x - textPainter.width / 2, size.width - textPainter.width),
      );
      textPainter.paint(
        canvas,
        Offset(clampedX, topPad + chartHeight + 6),
      );
    }

    void drawSeries(List<double> values, Color color) {
      if (values.isEmpty) return;
      final path = Path();
      final offsets = <Offset>[];

      for (var i = 0; i < values.length; i++) {
        final x = leftPad + stepX * i;
        final y = yForValue(values[i]);
        offsets.add(Offset(x, y));
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }

      final linePaint = Paint()
        ..color = color
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, linePaint);

      final dotFill = Paint()..color = color;
      for (final point in offsets) {
        canvas.drawCircle(point, 2.6, dotFill);
      }
    }

    switch (metric) {
      case _ChartMetric.bloodPressure:
        drawSeries(
          points.map((e) => e.systolic).toList(),
          NephoraColors.primary,
        );
        drawSeries(
          points.map((e) => e.diastolic).toList(),
          NephoraColors.danger,
        );
      case _ChartMetric.weight:
        drawSeries(
          points.map((e) => e.postWeightKg).toList(),
          NephoraColors.primary,
        );
      case _ChartMetric.fluid:
        drawSeries(
          points.map((e) => e.fluidLiters).toList(),
          NephoraColors.primary,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _HdTrendChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.metric != metric;
  }
}
