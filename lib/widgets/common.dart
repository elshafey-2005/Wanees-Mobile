import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';

enum LogoStyle { onDark, colored, avatar }

/// اللوجو من الصور الأصلية (assets/images) مع دعم fallback آمن في حال عدم تحميل الصورة.
class WaneesLogo extends StatelessWidget {
  final double size;
  final LogoStyle style;
  const WaneesLogo({super.key, this.size = 120, this.style = LogoStyle.onDark});

  Widget _img(String name, double d, {bool showDottedBorder = false}) {
    return Image.asset(
      'assets/images/$name',
      width: d,
      height: d,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: d,
          height: d,
          child: CustomPaint(
            painter: _WaneesEmblemPainter(
              showDottedBorder: showDottedBorder,
              transparentBg: false,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (style) {
      case LogoStyle.onDark:
        return _img('logo_white.png', size, showDottedBorder: false);
      case LogoStyle.colored:
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration:
              const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: _img('logo_colored.png', size / 1.398, showDottedBorder: true),
        );
      case LogoStyle.avatar:
        return Container(
          width: size,
          height: size,
          decoration:
              const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: _img('logo_colored.png', size, showDottedBorder: true),
        );
    }
  }
}

class _WaneesEmblemPainter extends CustomPainter {
  final bool showDottedBorder;
  final bool transparentBg;

  _WaneesEmblemPainter({
    required this.showDottedBorder,
    required this.transparentBg,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 1. Draw Outer Dotted Orange Border
    if (showDottedBorder) {
      final dottedPaint = Paint()
        ..color = AppColors.orange.withValues(alpha: 0.85)
        ..style = PaintingStyle.fill;

      const totalDots = 64;
      const stepAngle = (2 * math.pi) / totalDots;
      final dotRadius = radius * 0.96;

      for (int i = 0; i < totalDots; i++) {
        final angle = i * stepAngle;
        final x = center.dx + dotRadius * math.cos(angle);
        final y = center.dy + dotRadius * math.sin(angle);
        canvas.drawCircle(Offset(x, y), size.width * 0.007, dottedPaint);
      }
    }

    // 2. Inner White Background Circle
    final bgRadius = showDottedBorder ? radius * 0.88 : radius;
    if (!transparentBg) {
      final bgPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, bgRadius, bgPaint);
    }

    // 3. Split Circle (Left Navy #0D4050, Right Teal #176B70)
    final emblemRadius = bgRadius * 0.76;
    final rect = Rect.fromCircle(center: center, radius: emblemRadius);

    final leftNavyPaint = Paint()
      ..color = const Color(0xFF0D4050)
      ..style = PaintingStyle.fill;

    final rightTealPaint = Paint()
      ..color = const Color(0xFF176B70)
      ..style = PaintingStyle.fill;

    canvas.drawArc(rect, math.pi / 2, math.pi, true, leftNavyPaint);
    canvas.drawArc(rect, -math.pi / 2, math.pi, true, rightTealPaint);

    // 4. Center White Location Pin & Opposing Face Profiles Cutout
    final cutoutPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    final pinCenter = Offset(center.dx, center.dy - emblemRadius * 0.12);
    final pinHeadRadius = emblemRadius * 0.44;

    path.addOval(Rect.fromCircle(center: pinCenter, radius: pinHeadRadius));

    final stemPath = Path();
    final topY = pinCenter.dy + pinHeadRadius * 0.1;
    final bottomY = center.dy + emblemRadius * 0.92;

    stemPath.moveTo(center.dx - pinHeadRadius * 0.82, topY);

    // Left Face Profile
    stemPath.cubicTo(
      center.dx - pinHeadRadius * 0.70, topY + (bottomY - topY) * 0.20,
      center.dx - pinHeadRadius * 0.25, topY + (bottomY - topY) * 0.32,
      center.dx - pinHeadRadius * 0.36, topY + (bottomY - topY) * 0.44,
    );
    stemPath.cubicTo(
      center.dx - pinHeadRadius * 0.16, topY + (bottomY - topY) * 0.58,
      center.dx - pinHeadRadius * 0.42, topY + (bottomY - topY) * 0.66,
      center.dx - pinHeadRadius * 0.22, topY + (bottomY - topY) * 0.78,
    );
    stemPath.cubicTo(
      center.dx - pinHeadRadius * 0.10, topY + (bottomY - topY) * 0.88,
      center.dx - pinHeadRadius * 0.32, bottomY,
      center.dx, bottomY,
    );

    // Right Face Profile (symmetric)
    stemPath.cubicTo(
      center.dx + pinHeadRadius * 0.32, bottomY,
      center.dx + pinHeadRadius * 0.10, topY + (bottomY - topY) * 0.88,
      center.dx + pinHeadRadius * 0.22, topY + (bottomY - topY) * 0.78,
    );
    stemPath.cubicTo(
      center.dx + pinHeadRadius * 0.42, topY + (bottomY - topY) * 0.66,
      center.dx + pinHeadRadius * 0.16, topY + (bottomY - topY) * 0.54,
      center.dx + pinHeadRadius * 0.36, topY + (bottomY - topY) * 0.44,
    );
    stemPath.cubicTo(
      center.dx + pinHeadRadius * 0.25, topY + (bottomY - topY) * 0.32,
      center.dx + pinHeadRadius * 0.70, topY + (bottomY - topY) * 0.20,
      center.dx + pinHeadRadius * 0.82, topY,
    );
    stemPath.close();

    final combinedPath = Path.combine(PathOperation.union, path, stemPath);
    canvas.drawPath(combinedPath, cutoutPaint);

    // 5. Orange / Gold Dot inside Pin Head
    final dotPaint = Paint()
      ..color = const Color(0xFFF4AE37)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(center.dx, pinCenter.dy - pinHeadRadius * 0.15), pinHeadRadius * 0.34, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _WaneesEmblemPainter oldDelegate) =>
      oldDelegate.showDottedBorder != showDottedBorder ||
      oldDelegate.transparentBg != transparentBg;
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  const PrimaryButton(
      {super.key, required this.label, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: AppColors.navy,
          disabledBackgroundColor: AppColors.orange.withValues(alpha: .6),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.navy))
            : Text(label),
      ),
    );
  }
}

class OutlinedAction extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool navyBorder;
  const OutlinedAction(
      {super.key,
      required this.label,
      required this.onPressed,
      this.icon,
      this.navyBorder = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 20),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          backgroundColor: navyBorder ? null : Colors.white,
          side: BorderSide(
              color: navyBorder ? AppColors.navy : AppColors.border,
              width: navyBorder ? 1.5 : 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class AppField extends StatefulWidget {
  final String label;
  final String? hint;
  final IconData? icon;
  final bool password;
  final bool phone;
  final TextEditingController? controller;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  const AppField({
    super.key,
    required this.label,
    this.hint,
    this.icon,
    this.password = false,
    this.phone = false,
    this.controller,
    this.keyboard,
    this.validator,
    this.onChanged,
  });

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  bool _hidden = true;

  OutlineInputBorder _b(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: c));

  @override
  Widget build(BuildContext context) {
    Widget field = TextFormField(
      controller: widget.controller,
      obscureText: widget.password && _hidden,
      keyboardType: widget.phone ? TextInputType.phone : widget.keyboard,
      validator: widget.validator,
      onChanged: widget.onChanged,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: widget.phone ? '10 1234 5678' : widget.hint,
        hintStyle: const TextStyle(color: Color(0xFF8A9AA3)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        prefixIcon: widget.password
            ? const Icon(Icons.lock_outline, color: AppColors.muted)
            : (widget.icon != null && !widget.phone
                ? Icon(widget.icon, color: AppColors.muted)
                : null),
        prefix: widget.phone
            ? const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Text('+20',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)))
            : null,
        suffixIcon: widget.password
            ? IconButton(
                icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: AppColors.muted),
                onPressed: () => setState(() => _hidden = !_hidden))
            : null,
        enabledBorder: _b(AppColors.border),
        focusedBorder: _b(AppColors.orange),
        errorBorder: _b(Colors.red.shade300),
        focusedErrorBorder: _b(Colors.red.shade400),
      ),
    );
    if (widget.phone) {
      field = Directionality(textDirection: TextDirection.ltr, child: field);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        const SizedBox(height: 8),
        field,
        const SizedBox(height: 18),
      ],
    );
  }
}

class AuthScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? hero;
  final List<Widget> children;
  final Widget? bottom;
  final bool showBack;

  const AuthScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.hero,
    required this.children,
    this.bottom,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showBack)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hero != null) ...[const SizedBox(height: 12), hero!],
                      const SizedBox(height: 20),
                      Text(title,
                          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 8),
                        Text(subtitle!,
                            style: const TextStyle(
                                fontSize: 16, color: AppColors.muted, height: 1.5)),
                      ],
                      const SizedBox(height: 28),
                      ...children,
                    ],
                  ),
                ),
              ),
              if (bottom != null) ...[bottom!, const SizedBox(height: 16)],
            ],
          ),
        ),
      ),
    );
  }
}

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color fg;
  const IconBadge({super.key, required this.icon, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) => Container(
        width: 74,
        height: 74,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(22)),
        child: Icon(icon, color: fg, size: 34),
      );
}

class OtpBoxes extends StatefulWidget {
  final int length;
  final ValueChanged<String> onChanged;
  const OtpBoxes({super.key, this.length = 4, required this.onChanged});

  @override
  State<OtpBoxes> createState() => _OtpBoxesState();
}

class _OtpBoxesState extends State<OtpBoxes> {
  late final _c = List.generate(widget.length, (_) => TextEditingController());
  late final _f = List.generate(widget.length, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _c) {
      c.dispose();
    }
    for (final f in _f) {
      f.dispose();
    }
    super.dispose();
  }

  void _changed(int i, String v) {
    if (v.isNotEmpty && i < widget.length - 1) _f[i + 1].requestFocus();
    if (v.isEmpty && i > 0) _f[i - 1].requestFocus();
    widget.onChanged(_c.map((e) => e.text).join());
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(widget.length, (i) {
          return Container(
            width: 62,
            height: 74,
            margin: const EdgeInsets.symmetric(horizontal: 7),
            child: TextField(
              controller: _c[i],
              focusNode: _f[i],
              autofocus: i == 0,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              onChanged: (v) => _changed(i, v),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: AppColors.orange, width: 1.5)),
              ),
            ),
          );
        }),
      ),
    );
  }
}

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.navy,
    ));
}
