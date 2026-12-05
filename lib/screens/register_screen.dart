import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'login_screen.dart';
import 'otp_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _agree = false;
  bool _loading = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_agree) {
      toast(context, 'لازم توافق على الشروط وسياسة الخصوصية');
      return;
    }
    setState(() => _loading = true);
    await AuthService.instance.register(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      password: _pass.text,
    );
    await AuthService.instance.sendOtp(_phone.text.trim());
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => OtpScreen(phone: _phone.text.trim(), toNeeds: true)));
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _pass]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'إنشاء حساب',
      subtitle: 'بياناتك في أمان، ومش هنبعت رسايل مزعجة.',
      bottom: Center(
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('عندك حساب؟ ', style: TextStyle(color: AppColors.muted)),
          GestureDetector(
            onTap: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const LoginScreen())),
            child: const Text('تسجيل الدخول',
                style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.w800)),
          ),
        ]),
      ),
      children: [
        Form(
          key: _form,
          child: Column(children: [
            AppField(
                label: 'الاسم بالكامل',
                hint: 'اكتب اسمك',
                icon: Icons.person_outline,
                controller: _name,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'اكتب اسمك' : null),
            AppField(
                label: 'رقم الموبايل',
                phone: true,
                controller: _phone,
                validator: (v) =>
                    (v == null || v.trim().length < 10) ? 'اكتب رقم صح' : null),
            AppField(
                label: 'البريد الإلكتروني (اختياري)',
                hint: 'name@example.com',
                icon: Icons.mail_outline,
                keyboard: TextInputType.emailAddress,
                controller: _email),
            AppField(
              label: 'كلمة السر',
              password: true,
              controller: _pass,
              validator: (v) => (v == null || v.length < 8 || !RegExp(r'\d').hasMatch(v))
                  ? '٨ حروف على الأقل، فيها رقم'
                  : null,
            ),
          ]),
        ),
        const Text('٨ حروف على الأقل، فيها رقم',
            style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 18),
        Row(children: [
          Checkbox(
            value: _agree,
            activeColor: AppColors.navy,
            onChanged: (v) => setState(() => _agree = v ?? false),
          ),
          const Text('موافق على '),
          const Text('الشروط وسياسة الخصوصية',
              style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 14),
        PrimaryButton(label: 'متابعة', loading: _loading, onPressed: _submit),
        const SizedBox(height: 16),
      ],
    );
  }
}
