import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  Timer? _t;
  late final AnimationController _entryController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..forward();

  late final AnimationController _dotsController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  late final Animation<double> _fadeAnim = CurvedAnimation(
    parent: _entryController,
    curve: Curves.easeIn,
  );

  late final Animation<double> _scaleAnim = CurvedAnimation(
    parent: _entryController,
    curve: Curves.easeOutBack,
  );

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      Navigator.pushReplacement(
          context, slideRoute(const OnboardingScreen()));
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _entryController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth, h = c.maxHeight, s = w / 390;

        Widget at(double yFrac, Widget child) => Positioned(
              top: yFrac * h,
              left: 0,
              right: 0,
              child: FractionalTranslation(
                  translation: const Offset(0, -.5), child: Center(child: child)),
            );

        return FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.85, end: 1.0).animate(_scaleAnim),
            child: Stack(children: [
              Positioned.fill(
                  child: CustomPaint(painter: _RingsPainter(.3705 * h, .4627 * w, .6685 * w))),
              at(.3514, const WaneesLogo(size: 132)),
              at(
                  .4891,
                  Text('Wanees',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 44 * s,
                          fontWeight: FontWeight.w700,
                          height: 1))),
              at(
                  .5453,
                  Text('ونيس',
                      style: TextStyle(
                          color: AppColors.orange,
                          fontSize: 34 * s,
                          fontWeight: FontWeight.w400,
                          height: 1))),
              at(
                .8386,
                AnimatedBuilder(
                  animation: _dotsController,
                  builder: (context, child) {
                    final val = (_dotsController.value * 3).floor() % 3;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (i) {
                        final isActive = i == val;
                        return Container(
                          width: (isActive ? 16 : 8) * s,
                          height: 8 * s,
                          margin: EdgeInsets.symmetric(horizontal: 4 * s),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.orange
                                : AppColors.orange.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(4 * s),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
              at(
                  .877,
                  Text('كل مسافر يستاهل ونيس',
                      style: TextStyle(
                          color: const Color(0xFFC9D6DB),
                          fontSize: 17 * s,
                          fontWeight: FontWeight.w300))),
            ]),
          ),
        );
      }),
    );
  }
}

class _RingsPainter extends CustomPainter {
  final double cy, r1, r2;
  _RingsPainter(this.cy, this.r1, this.r2);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: .1)
      ..strokeWidth = 1;
    final c = Offset(size.width / 2, cy);
    canvas.drawCircle(c, r1, p);
    canvas.drawCircle(c, r2, p);
  }

  @override
  bool shouldRepaint(_RingsPainter o) => o.cy != cy || o.r1 != r1;
}
