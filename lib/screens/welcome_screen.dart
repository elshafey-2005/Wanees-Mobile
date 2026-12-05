import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: LayoutBuilder(builder: (context, c) {
        final s = c.maxWidth / 390;
        final cardTop = 302 * s;
        return Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _DecorPainter(s))),
          Positioned(
            top: 84 * s,
            left: 0,
            right: 0,
            child: Column(children: [
              WaneesLogo(size: 105 * s),
              SizedBox(height: 36 * s),
              Text('Wanees',
                  style: TextStyle(
                      color: const Color(0xFFEFF3F5),
                      fontSize: 37 * s,
                      fontWeight: FontWeight.w700,
                      height: 1)),
            ]),
          ),
          Positioned(
            top: cardTop,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(24 * s, 30 * s, 24 * s, 0),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(33 * s)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('أهلاً بيك في ونيس',
                        style: TextStyle(
                            fontSize: 30 * s, fontWeight: FontWeight.w700, height: 1.2)),
                    SizedBox(height: 8 * s),
                    Text('سجّل عشان نحفظ رحلاتك واحتياجاتك، ونوصّلك أسرع كل مرة.',
                        style: TextStyle(
                            fontSize: 16 * s,
                            color: AppColors.muted,
                            height: 1.5,
                            fontWeight: FontWeight.w300)),
                    SizedBox(height: 28 * s),
                    PrimaryButton(
                        label: 'إنشاء حساب جديد',
                        onPressed: () => Navigator.push(
                            context, slideRoute(const RegisterScreen()))),
                    SizedBox(height: 14 * s),
                    OutlinedAction(
                        label: 'تسجيل الدخول',
                        navyBorder: true,
                        onPressed: () => Navigator.push(
                            context, slideRoute(const LoginScreen()))),
                    SizedBox(height: 18 * s),
                    Row(children: [
                      const Expanded(child: Divider(color: AppColors.border)),
                      Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14 * s),
                          child: Text('أو',
                              style: TextStyle(
                                  color: AppColors.muted, fontSize: 14 * s))),
                      const Expanded(child: Divider(color: AppColors.border)),
                    ]),
                    SizedBox(height: 18 * s),
                    OutlinedAction(
                        label: 'المتابعة بحساب Google',
                        icon: Icons.mail_outline,
                        onPressed: () =>
                            toast(context, 'تسجيل Google هيتضاف مع الـ API')),
                    SizedBox(height: 18 * s),
                    Center(
                      child: Column(children: [
                        GestureDetector(
                          onTap: () {
                            AuthService.instance.continueAsGuest();
                            Navigator.pushAndRemoveUntil(
                                context,
                                slideRoute(const MainShell()),
                                (_) => false);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Text('كمّل كضيف',
                                style: TextStyle(
                                    color: AppColors.teal,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16 * s)),
                          ),
                        ),
                        Text('تقدر تستخدم الخريطة من غير حساب',
                            style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 14 * s,
                                fontWeight: FontWeight.w300)),
                        SizedBox(height: 24 * s),
                      ]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

class _DecorPainter extends CustomPainter {
  final double s;
  _DecorPainter(this.s);

  @override
  void paint(Canvas canvas, Size size) {
    final light = Paint()..color = const Color(0xFF1C4B5C);
    final navy = Paint()..color = AppColors.navy;
    canvas.drawCircle(Offset(81 * s, 298 * s), 169 * s, light);
    canvas.drawCircle(Offset(80 * s, 245 * s), 79 * s, navy);
    canvas.drawCircle(Offset(80 * s, 246 * s), 26 * s, light);
  }

  @override
  bool shouldRepaint(_DecorPainter o) => o.s != s;
}
