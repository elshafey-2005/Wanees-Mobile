import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'forgot_password_screen.dart';
import 'main_shell.dart';
import 'otp_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await AuthService.instance.login(_phone.text.trim(), _pass.text);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
  }

  @override
  void dispose() {
    _phone.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'تسجيل الدخول',
      subtitle: 'أهلاً بيك تاني، وحشتنا.',
      bottom: Center(
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('معندكش حساب؟ ', style: TextStyle(color: AppColors.muted)),
          GestureDetector(
            onTap: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const RegisterScreen())),
            child: const Text('إنشاء حساب',
                style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.w800)),
          ),
        ]),
      ),
      children: [
        Form(
          key: _form,
          child: Column(children: [
            AppField(
                label: 'رقم الموبايل',
                phone: true,
                controller: _phone,
                validator: (v) =>
                    (v == null || v.trim().length < 10) ? 'اكتب رقم صح' : null),
            AppField(
                label: 'كلمة السر',
                password: true,
                controller: _pass,
                validator: (v) => (v == null || v.isEmpty) ? 'اكتب كلمة السر' : null),
          ]),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GestureDetector(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
            child: const Text('نسيت كلمة السر؟',
                style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(label: 'دخول', loading: _loading, onPressed: _login),
        const SizedBox(height: 14),
        OutlinedAction(
          label: 'ادخل بكود على الموبايل',
          icon: Icons.chat_bubble_outline,
          onPressed: () {
            if (_phone.text.trim().length < 10) {
              toast(context, 'اكتب رقم الموبايل الأول');
              return;
            }
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => OtpScreen(phone: _phone.text.trim(), toNeeds: false)));
          },
        ),
      ],
    );
  }
}
