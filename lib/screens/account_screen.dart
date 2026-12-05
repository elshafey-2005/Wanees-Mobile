import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'welcome_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  static const _names = {
    'wheelchair': 'كرسي متحرك',
    'lowVision': 'ضعف نظر',
    'hearing': 'ضعف سمع',
    'elderly': 'كبار السن',
    'kids': 'مسافر مع أطفال',
    'none': 'مش محتاج دلوقتي',
  };

  @override
  Widget build(BuildContext context) {
    final u = AuthService.instance.user;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('حسابي',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: AppColors.navy, borderRadius: BorderRadius.circular(24)),
            child: Row(children: [
              const WaneesLogo(size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u?.name ?? 'ضيف',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(u == null ? 'سجّل عشان نحفظ رحلاتك' : '+20 ${u.phone}',
                      style: const TextStyle(color: Color(0xFFB7C6CE))),
                ]),
              ),
            ]),
          ),
          if (u != null && u.needs.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('احتياجاتك',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final n in u.needs) Chip(label: Text(_names[n] ?? n)),
              if (u.stepFreeAlways) const Chip(label: Text('مسار من غير سلالم')),
            ]),
          ],
          const SizedBox(height: 30),
          OutlinedAction(
            label: u == null ? 'تسجيل الدخول' : 'تسجيل الخروج',
            onPressed: () {
              AuthService.instance.logout();
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                  (_) => false);
            },
          ),
        ],
      ),
    );
  }
}
