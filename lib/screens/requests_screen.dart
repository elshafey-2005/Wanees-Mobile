import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/help_request.dart';
import '../services/help_service.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  String _status(HelpStatus s) => switch (s) {
        HelpStatus.searching => 'بندوّر على مساعد...',
        HelpStatus.onTheWay => 'المساعد في الطريق ليك',
        HelpStatus.done => 'خلص',
      };

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: HelpService.instance,
        builder: (_, __) {
          final list = HelpService.instance.requests;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('طلباتي',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Center(
                      child: Text('لسه مفيش طلبات',
                          style: TextStyle(color: AppColors.muted, fontSize: 17))),
                ),
              for (final r in list)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.border)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text(r.id,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                            color: AppColors.orange.withOpacity(.2),
                            borderRadius: BorderRadius.circular(12)),
                        child: Text(_status(r.status),
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text(r.location, style: const TextStyle(color: AppColors.muted)),
                    if (r.note != null) ...[
                      const SizedBox(height: 4),
                      Text('ملاحظة: ${r.note}'),
                    ],
                  ]),
                ),
            ],
          );
        },
      ),
    );
  }
}
