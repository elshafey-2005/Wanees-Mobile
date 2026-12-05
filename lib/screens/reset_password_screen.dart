import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'main_shell.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  String _code = '';
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  bool _loading = false;

  int get _strength {
    final p = _p1.text;
    var s = 0;
    if (p.length >= 8) s++;
    if (RegExp(r'\d').hasMatch(p)) s++;
    if (RegExp(r'[A-Za-z]').hasMatch(p) && RegExp(r'[^A-Za-z0-9]').hasMatch(p)) s++;
    if (p.length >= 12) s++;
    return s;
  }

  static const _labels = ['ضعيفة', 'ضعيفة', 'مقبولة', 'كلمة سر قوية', 'كلمة سر قوية'];

  Future<void> _save() async {
    if (_code.length != 4) return toast(context, 'اكتب الكود كامل');
    if (_p1.text.length < 8) return toast(context, '٨ حروف على الأقل');
    if (_p1.text != _p2.text) return toast(context, 'كلمتين السر مش زي بعض');
    setState(() => _loading = true);
    await AuthService.instance.resetPassword(_code, _p1.text);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
  }

  @override
  void dispose() {
    _p1.dispose();
    _p2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'كلمة سر جديدة',
      subtitle: 'اكتب الكود اللي وصلك، وبعدها اختار كلمة سر جديدة.',
      bottom: PrimaryButton(label: 'حفظ ودخول', loading: _loading, onPressed: _save),
      children: [
        const Text('الكود', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        const SizedBox(height: 10),
        Align(
            alignment: AlignmentDirectional.centerStart,
            child: OtpBoxes(onChanged: (v) => _code = v)),
        const SizedBox(height: 22),
        AppField(
            label: 'كلمة السر الجديدة',
            password: true,
            controller: _p1,
            onChanged: (_) => setState(() {})),
        Transform.translate(
          offset: const Offset(0, -10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: Container(
                    height: 5,
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    decoration: BoxDecoration(
                      color: i < _strength ? AppColors.teal : AppColors.border,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 6),
            Text(_labels[_strength],
                style: const TextStyle(color: AppColors.teal, fontSize: 14)),
          ]),
        ),
        const SizedBox(height: 14),
        AppField(label: 'أكّد كلمة السر', password: true, controller: _p2),
      ],
    );
  }
}
