enum HelpStatus { searching, onTheWay, done }

class HelpRequest {
  final String id;
  final String location;
  final String? note;
  final DateTime createdAt;
  HelpStatus status;

  HelpRequest({
    required this.id,
    required this.location,
    this.note,
    required this.createdAt,
    this.status = HelpStatus.searching,
  });
}
