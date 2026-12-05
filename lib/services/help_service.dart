import 'package:flutter/foundation.dart';
import '../models/help_request.dart';

/// Mock service لطلب مساعد. غيّره لـ API/WebSocket بعدين.
class HelpService extends ChangeNotifier {
  HelpService._();
  static final instance = HelpService._();

  final List<HelpRequest> requests = [];

  Future<HelpRequest> request(String location, {String? note}) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final r = HelpRequest(
      id: 'W-${1000 + requests.length + 1}',
      location: location,
      note: note,
      createdAt: DateTime.now(),
    );
    requests.insert(0, r);
    notifyListeners();
    Future.delayed(const Duration(seconds: 4), () {
      r.status = HelpStatus.onTheWay;
      notifyListeners();
    });
    return r;
  }
}
