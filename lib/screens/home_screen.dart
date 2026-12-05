import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/map_service.dart';
import '../services/trip_service.dart';
import '../widgets/common.dart';
import '../widgets/help_sheet.dart';
import '../widgets/search_sheet.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenMap;
  final ValueChanged<AirportPlace>? onSelectPlace;

  const HomeScreen({
    super.key,
    required this.onOpenMap,
    this.onSelectPlace,
  });

  static const _cats = [
    (Icons.meeting_room_outlined, 'البوابات'),
    (Icons.wc, 'حمامات'),
    (Icons.mosque_outlined, 'مصلى'),
    (Icons.local_cafe_outlined, 'أكل وكافيه'),
    (Icons.elevator_outlined, 'أسانسير'),
    (Icons.luggage_outlined, 'الشنط'),
    (Icons.payments_outlined, 'صرافة'),
    (Icons.help_outline, 'استعلامات'),
  ];

  String get _greeting => DateTime.now().hour < 12 ? 'صباح الخير' : 'مساء الخير';

  void _openSearch(BuildContext context, [String? category]) {
    showSearchSheet(
      context,
      initialCategory: category,
      onPlaceSelected: (place) {
        if (onSelectPlace != null) {
          onSelectPlace!(place);
        } else {
          onOpenMap();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = TripService.nextTrip();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(children: [
            Container(
              width: 52,
              height: 52,
              child: const WaneesLogo(size: 52, style: LogoStyle.avatar),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_greeting,
                    style: const TextStyle(color: AppColors.muted, fontSize: 15)),
                const Text('رايح فين النهارده؟',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              ]),
            ),
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border)),
              child: const Icon(Icons.notifications_none),
            ),
          ]),
          const SizedBox(height: 16),

          // Active Functional Search Bar
          GestureDetector(
            onTap: () => _openSearch(context),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border)),
              child: Row(children: const [
                Icon(Icons.search, color: AppColors.navy),
                SizedBox(width: 12),
                Text('دوّر على بوابة، حمام، مطعم...',
                    style: TextStyle(color: Color(0xFF8A9AA3), fontSize: 16)),
              ]),
            ),
          ),
          const SizedBox(height: 16),

          // Next Flight Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: AppColors.navy, borderRadius: BorderRadius.circular(28)),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
                Text('رحلتك الجاية', style: TextStyle(color: Color(0xFFB7C6CE))),
                Text('مثال', style: TextStyle(color: Color(0xFFB7C6CE))),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Text(trip.from,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    child: _Dotted(),
                  ),
                ),
                Text(trip.to,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Text.rich(TextSpan(
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    children: [
                      const TextSpan(text: 'البوابة '),
                      TextSpan(
                          text: trip.gate,
                          style: const TextStyle(
                              color: AppColors.orange, fontWeight: FontWeight.w800)),
                      TextSpan(text: ' · الصعود ${trip.boarding}'),
                    ])),
                const Spacer(),
                GestureDetector(
                  onTap: onOpenMap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(14)),
                    child: const Text('ودّيني',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 14),

          // Assistance Help Card
          GestureDetector(
            onTap: () => showHelpSheet(context),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: AppColors.orange, borderRadius: BorderRadius.circular(26)),
              child: Row(children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                      color: AppColors.navy, shape: BoxShape.circle),
                  child: const Icon(Icons.help_outline, color: AppColors.orange, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                    Text('اطلب ونيس',
                        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                    Text('مساعد يجيلك لحد مكانك'),
                  ]),
                ),
                const Icon(Icons.arrow_back),
                const SizedBox(width: 6),
              ]),
            ),
          ),
          const SizedBox(height: 22),

          Row(children: [
            const Text('بتدوّر على إيه؟',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const Spacer(),
            GestureDetector(
              onTap: () => _openSearch(context),
              child: const Text('الكل', style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold)),
            ),
          ]),
          const SizedBox(height: 12),

          // Quick Category Grid
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            childAspectRatio: .82,
            children: [
              for (final c in _cats)
                GestureDetector(
                  onTap: () => _openSearch(context, c.$2),
                  child: Column(children: [
                    Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border)),
                      child: Icon(c.$1, color: AppColors.navy),
                    ),
                    const SizedBox(height: 6),
                    Text(c.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ]),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Current Location Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border)),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: .2), shape: BoxShape.circle),
                child: const Center(
                    child: CircleAvatar(radius: 13, backgroundColor: AppColors.orange)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                  Text('إنت هنا', style: TextStyle(color: AppColors.muted)),
                  Text('مبنى ٢ · الدور الأول · جنب السوق الحرة',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                ]),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Dotted extends StatelessWidget {
  const _Dotted();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, c) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
              (c.maxWidth / 6).floor(),
              (_) => Container(
                  width: 2, height: 2, color: AppColors.orange)),
        ),
      );
}
