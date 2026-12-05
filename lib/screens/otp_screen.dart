import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'main_shell.dart';
import 'needs_screen.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  final bool toNeeds; // تسجيل جديد -> شاشة الاحتياجات، دخول -> الرئيسية
  const OtpScreen({super.key, required this.phone, required this.toNeeds});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String _code = '';
  int _left = 45;
  Timer? _timer;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _left = 45;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left == 0) {
        t.cancel();
      } else if (mounted) {
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _masked {
    final p = widget.phone;
    if (p.length < 4) return p;
    return '+20 ${p.substring(0, 2)}•• •••• ';
  }

  Future<void> _confirm() async {
    setState(() => _loading = true);
    final ok = await AuthService.instance.verifyOtp(_code);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) {
      toast(context, 'الكود غلط، جرّب تاني');
      return;
    }
    if (!widget.toNeeds) {
      // دخول بكود: نعمل session وهمي لحد ما الـ API يجهز
      await AuthService.instance.login(widget.phone, '');
    }
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
            builder: (_) => widget.toNeeds ? const NeedsScreen() : const MainShell()),
        (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_left ~/ 60).toString().padLeft(2, '0');
    final ss = (_left % 60).toString().padLeft(2, '0');
    return AuthScaffold(
      title: 'أكّد رقم موبايلك',
      subtitle: 'بعتنالك كود من ٤ أرقام على $_masked',
      hero: const IconBadge(
          icon: Icons.chat_bubble_outline, bg: AppColors.orange, fg: AppColors.navy),
      bottom: PrimaryButton(
          label: 'تأكيد',
          loading: _loading,
          onPressed: _code.length == 4 ? _confirm : null),
      children: [
        OtpBoxes(onChanged: (v) => setState(() => _code = v)),
        const SizedBox(height: 28),
        Center(
          child: _left > 0
              ? Text('تقدر تبعت كود جديد بعد $mm:$ss',
                  style: const TextStyle(color: AppColors.muted, fontSize: 16))
              : TextButton(
                  onPressed: () {
                    AuthService.instance.sendOtp(widget.phone);
                    setState(_start);
                  },
                  child: const Text('ابعت كود جديد')),
        ),
        const SizedBox(height: 18),
        Center(
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Text('الرقم غلط؟ غيّره',
                style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}
