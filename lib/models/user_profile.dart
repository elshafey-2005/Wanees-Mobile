class UserProfile {
  final String name;
  final String phone;
  final String? email;
  Set<String> needs;
  bool stepFreeAlways;

  UserProfile({
    required this.name,
    required this.phone,
    this.email,
    Set<String>? needs,
    this.stepFreeAlways = false,
  }) : needs = needs ?? {};
}
