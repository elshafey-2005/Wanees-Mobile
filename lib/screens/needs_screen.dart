import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'main_shell.dart';

class NeedsScreen extends StatefulWidget {
  const NeedsScreen({super.key});
  @override
  State<NeedsScreen> createState() => _NeedsScreenState();
}

class _NeedsScreenState extends State<NeedsScreen> {
  static const _opts = [
    ('wheelchair', Icons.accessible, 'كرسي متحرك'),
    ('lowVision', Icons.visibility_off_outlined, 'ضعف نظر'),
    ('hearing', Icons.hearing_disabled_outlined, 'ضعف سمع'),
    ('elderly', Icons.elderly, 'كبار السن'),
    ('kids', Icons.family_restroom, 'مسافر مع أطفال'),
    ('none', Icons.check, 'مش محتاج دلوقتي'),
  ];

  final Set<String> _sel = {'wheelchair'};
  bool _stepFree = true;

  void _toggle(String id) => setState(() {
        if (id == 'none') {
          _sel
            ..clear()
            ..add('none');
        } else {
          _sel.remove('none');
          _sel.contains(id) ? _sel.remove(id) : _sel.add(id);
        }
      });

  void _done() {
    final u = AuthService.instance.user;
    if (u != null) {
      u.needs = {..._sel};
      u.stepFreeAlways = _stepFree;
    }
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 14),
              Row(children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 52,
                    height: 8,
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    decoration: BoxDecoration(
                        color: i == 0 ? AppColors.orange : AppColors.navy,
                        borderRadius: BorderRadius.circular(4)),
                  ),
                const Spacer(),
                TextButton(
                    onPressed: _done,
                    child: const Text('تخطي',
                        style: TextStyle(color: AppColors.muted, fontSize: 17))),
              ]),
              const SizedBox(height: 20),
              const Text('محتاج ونيس في إيه؟',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('اختار كل اللي يناسبك عشان نجهّزلك المساعدة والمسار الصح. تقدر تغيّره في أي وقت.',
                  style: TextStyle(fontSize: 16, color: AppColors.muted, height: 1.5)),
              const SizedBox(height: 22),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.45,
                children: [
                  for (final o in _opts) _tile(o.$1, o.$2, o.$3),
                ],
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => setState(() => _stepFree = !_stepFree),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    Icon(_stepFree ? Icons.check_box : Icons.check_box_outline_blank,
                        color: AppColors.navy, size: 28),
                    const SizedBox(width: 12),
                    const Expanded(
                        child: Text('دايماً مسار من غير سلالم',
                            style: TextStyle(fontSize: 16))),
                    const Icon(Icons.route_outlined, color: AppColors.navy),
                  ]),
                ),
              ),
              const Spacer(),
              PrimaryButton(label: 'يلا بينا', onPressed: _done),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(String id, IconData icon, String label) {
    final on = _sel.contains(id);
    return GestureDetector(
      onTap: () => _toggle(id),
      child: Stack(children: [
        Container(
          decoration: BoxDecoration(
            color: on ? AppColors.navy : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: on ? AppColors.navy : AppColors.border),
          ),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 30, color: on ? Colors.white : AppColors.navy),
              const SizedBox(height: 10),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: on ? Colors.white : AppColors.navy)),
            ]),
          ),
        ),
        if (on)
          const PositionedDirectional(
            top: 10,
            start: 10,
            child: CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.orange,
                child: Icon(Icons.check, size: 16, color: AppColors.navy)),
          ),
      ]),
    );
  }
}
