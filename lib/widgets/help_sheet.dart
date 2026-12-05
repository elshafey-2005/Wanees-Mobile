import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/help_request.dart';
import '../services/help_service.dart';
import 'common.dart';

/// زرار "اطلب ونيس": بيفتح الشيت ده من الرئيسية ومن الخريطة.
Future<void> showHelpSheet(BuildContext context,
    {String location = 'مبنى ٢ · الدور الأول · جنب السوق الحرة'}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _HelpSheet(location: location),
    ),
  );
}

class _HelpSheet extends StatefulWidget {
  final String location;
  const _HelpSheet({required this.location});

  @override
  State<_HelpSheet> createState() => _HelpSheetState();
}

class _HelpSheetState extends State<_HelpSheet> {
  final _note = TextEditingController();
  bool _loading = false;
  HelpRequest? _sent;

  Future<void> _send() async {
    setState(() => _loading = true);
    final r = await HelpService.instance
        .request(widget.location, note: _note.text.trim().isEmpty ? null : _note.text.trim());
    if (mounted) setState(() {
      _loading = false;
      _sent = r;
    });
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                      color: AppColors.border, borderRadius: BorderRadius.circular(3))),
            ),
            const SizedBox(height: 22),
            if (_sent == null) ..._form() else ..._done(),
          ],
        ),
      ),
    );
  }

  List<Widget> _form() => [
        const Text('تحب ونيس يجيلك؟',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('هنبعتلك مساعد حقيقي لحد مكانك.',
            style: TextStyle(color: AppColors.muted, fontSize: 15)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppColors.bg, borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            const Icon(Icons.my_location, color: AppColors.orange),
            const SizedBox(width: 12),
            Expanded(
                child: Text(widget.location,
                    style: const TextStyle(fontWeight: FontWeight.w600))),
          ]),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _note,
          decoration: InputDecoration(
            hintText: 'ملاحظة للمساعد (اختياري)',
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: AppColors.orange)),
          ),
        ),
        const SizedBox(height: 18),
        PrimaryButton(label: 'اطلب ونيس دلوقتي', loading: _loading, onPressed: _send),
      ];

  List<Widget> _done() => [
        const Center(
            child: IconBadge(
                icon: Icons.check_rounded, bg: AppColors.orange, fg: AppColors.navy)),
        const SizedBox(height: 16),
        const Center(
            child: Text('طلبك وصل',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800))),
        const SizedBox(height: 6),
        Center(
            child: Text('رقم الطلب ${_sent!.id} · متابعته من "طلباتي"',
                style: const TextStyle(color: AppColors.muted))),
        const SizedBox(height: 20),
        PrimaryButton(label: 'تمام', onPressed: () => Navigator.pop(context)),
      ];
}
