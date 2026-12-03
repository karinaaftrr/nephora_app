import 'package:flutter/material.dart';

/// Palet warna biru-putih Nephora yang bersih dan konsisten bergaya iOS.
class NephoraColors {
  static const Color primary = Color(0xFF0077FF);
  static const Color primaryDeep = Color(0xFF0A5CE6);
  static const Color primaryLight = Color(0xFF3B99FF);
  static const Color primarySoft = Color(0xFFEAF3FF);
  static const Color skyWashTop = Color(0xFFCDE3FF);
  static const Color skyWashMid = Color(0xFFEAF3FF);
  static const Color background = Color(0xFFF6F9FE);
  static const Color card = Color(0xFFFFFFFF);
  static const Color navy = Color(0xFF0D1B34);
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);
  static const Color border = Color(0xFFE7EFFA);
  static const Color success = Color(0xFF12B76A);
  static const Color successSoft = Color(0xFFE8FBF1);
  static const Color warning = Color(0xFFF79009);
  static const Color warningSoft = Color(0xFFFFF6E6);
  static const Color danger = Color(0xFFD92D20);
  static const Color dangerSoft = Color(0xFFFEECEB);
}

/// Latar belakang gradasi biru langit lembut di bagian atas layar
/// yang memudar halus ke putih bersih.
class NephoraPageBackground extends StatelessWidget {
  final Widget child;

  const NephoraPageBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: NephoraColors.background,
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 240,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      NephoraColors.skyWashTop.withValues(alpha: 0.85),
                      NephoraColors.skyWashMid.withValues(alpha: 0.45),
                      NephoraColors.background.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Headbar konsisten bergaya iOS yang bersih, ringan (semibold), dan simetris.
class NephoraHeaderBar extends StatelessWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onBack;
  final Widget? trailing;

  const NephoraHeaderBar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: Row(
        children: [
          SizedBox(
            width: 42,
            height: 42,
            child: showBackButton
                ? NephoraCircleButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    iconSize: 17,
                    tooltip: 'Kembali',
                    onTap: onBack ?? () => Navigator.maybePop(context),
                  )
                : null,
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: NephoraColors.navy,
              ),
            ),
          ),
          SizedBox(
            width: 42,
            height: 42,
            child: trailing,
          ),
        ],
      ),
    );
  }
}

/// Kartu putih membulat dengan bayangan halus dan border tipis.
class NephoraCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? backgroundColor;

  const NephoraCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.onTap,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? NephoraColors.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: NephoraColors.border, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0D1B34),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

/// Tombol ikon melingkar bergaya iOS yang bersih.
class NephoraCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool showBadge;
  final String? tooltip;
  final double iconSize;

  const NephoraCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.showBadge = false,
    this.tooltip,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final button = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          border: Border.all(color: NephoraColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0B0D1B34),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: iconSize, color: NephoraColors.navy),
            if (showBadge)
              Positioned(
                top: 9,
                right: 10,
                child: Container(
                  width: 7.5,
                  height: 7.5,
                  decoration: BoxDecoration(
                    color: NephoraColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.4),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Label pill kecil untuk status, poin, dan kategori.
class NephoraPillBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final EdgeInsetsGeometry padding;

  const NephoraPillBadge({
    super.key,
    required this.label,
    this.backgroundColor = NephoraColors.primarySoft,
    this.textColor = NephoraColors.primary,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class NephoraPeriodDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const NephoraPeriodDropdown({
    super.key,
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
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
