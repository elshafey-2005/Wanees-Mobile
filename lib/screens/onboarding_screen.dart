import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'welcome_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _arabic = true; // TODO: اربطه بـ locale لما الترجمة تتضاف

  void _next() => Navigator.pushReplacement(
      context, slideRoute(const WelcomeScreen()));

  Widget _lang(String t, bool selected, VoidCallback onTap, double s) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 40 * s,
          padding: EdgeInsets.symmetric(horizontal: 22 * s),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.navy : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: selected ? AppColors.navy : AppColors.border),
          ),
          child: Text(t,
              style: TextStyle(
                  color: selected ? Colors.white : AppColors.navy,
                  fontSize: 15 * s,
                  fontWeight: FontWeight.w600)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.route_outlined, 'اعرف طريقك', 'لبوابتك، الحمام، المصلى، أو أي مكان'),
      (Icons.help_outline, 'اطلب ونيس بضغطة', 'مساعد حقيقي يجيلك لحد مكانك'),
      (Icons.accessible, 'مسارات تناسبك', 'من غير سلالم، أو أقصر طريق'),
    ];
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          final s = c.maxWidth / 390;
          final ring = math.min(274 * s, c.maxHeight * .32);
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 24 * s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10 * s),
                Row(children: [
                  _lang('العربية', _arabic, () => setState(() => _arabic = true), s),
                  SizedBox(width: 8 * s),
                  _lang('English', !_arabic, () => setState(() => _arabic = false), s),
                  const Spacer(),
                  GestureDetector(
                    onTap: _next,
                    child: Text('تخطي',
                        style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 15 * s,
                            fontWeight: FontWeight.w400)),
                  ),
                ]),
                SizedBox(height: 14 * s),
                Center(
                  child: SizedBox(
                    width: ring,
                    height: ring,
                    child: CustomPaint(
                      painter: _DottedRing(),
                      child: Center(
                          child: WaneesLogo(size: ring * .766, style: LogoStyle.colored)),
                    ),
                  ),
                ),
                SizedBox(height: 22 * s),
                Text('مطارك من غير توهان',
                    style: TextStyle(
                        fontSize: 30 * s, fontWeight: FontWeight.w700, height: 1.2)),
                SizedBox(height: 10 * s),
                Text(
                    'ونيس بيوصلك لأي مكان جوه المطار، ولو محتاج مساعدة بيجيلك لحد عندك.',
                    style: TextStyle(
                        fontSize: 16 * s,
                        color: AppColors.muted,
                        height: 1.55,
                        fontWeight: FontWeight.w300)),
                SizedBox(height: 22 * s),
                for (final it in items)
                  Padding(
                    padding: EdgeInsets.only(bottom: 17 * s),
                    child: Row(children: [
                      Container(
                        width: 47 * s,
                        height: 47 * s,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15 * s),
                            border: Border.all(color: AppColors.border)),
                        child: Icon(it.$1, color: AppColors.navy, size: 22 * s),
                      ),
                      SizedBox(width: 14 * s),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(it.$2,
                                style: TextStyle(
                                    fontSize: 17 * s,
                                    fontWeight: FontWeight.w700,
                                    height: 1.3)),
                            Text(it.$3,
                                style: TextStyle(
                                    fontSize: 14 * s,
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w300,
                                    height: 1.3)),
                          ],
                        ),
                      ),
                    ]),
                  ),
                const Spacer(),
                Center(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                        width: 22 * s,
                        height: 6 * s,
                        decoration: BoxDecoration(
                            color: AppColors.orange,
                            borderRadius: BorderRadius.circular(4))),
                    for (var i = 0; i < 2; i++)
                      Container(
                          width: 6 * s,
                          height: 6 * s,
                          margin: EdgeInsetsDirectional.only(start: 6 * s),
                          decoration: const BoxDecoration(
                              color: AppColors.border, shape: BoxShape.circle)),
                  ]),
                ),
                SizedBox(height: 16 * s),
                PrimaryButton(label: 'يلا نبدأ', onPressed: _next),
                SizedBox(height: 16 * s),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _DottedRing extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2 - 1;
    final n = (2 * math.pi * r / 5.4).round();
    final p = Paint()..color = AppColors.orange.withValues(alpha: .55);
    final c = size.center(Offset.zero);
    for (var i = 0; i < n; i++) {
      final a = 2 * math.pi * i / n;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * r, 1.1, p);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
