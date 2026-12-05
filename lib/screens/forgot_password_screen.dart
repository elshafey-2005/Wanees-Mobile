import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'reset_password_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _phone = TextEditingController();
  bool _loading = false;

  Future<void> _send() async {
    if (_phone.text.trim().length < 10) {
      toast(context, 'اكتب رقم صح');
      return;
    }
    setState(() => _loading = true);
    await AuthService.instance.sendResetCode(_phone.text.trim());
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const ResetPasswordScreen()));
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'نسيت كلمة السر؟',
      subtitle: 'ولا يهمك. اكتب رقم موبايلك وهنبعتلك كود تغيّر بيه كلمة السر.',
      hero: const Align(
        alignment: AlignmentDirectional.centerStart,
        child: IconBadge(icon: Icons.lock, bg: AppColors.navy, fg: Colors.white),
      ),
      bottom: Center(
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('افتكرتها؟ ', style: TextStyle(color: AppColors.muted)),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Text('ارجع لتسجيل الدخول',
                style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.w800)),
          ),
        ]),
      ),
      children: [
        AppField(label: 'رقم الموبايل', phone: true, controller: _phone),
        const SizedBox(height: 6),
        PrimaryButton(label: 'ابعت الكود', loading: _loading, onPressed: _send),
      ],
    );
  }
}
