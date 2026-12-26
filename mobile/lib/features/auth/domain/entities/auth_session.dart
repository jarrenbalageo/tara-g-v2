class AuthSession {
  const AuthSession({
    required this.id,
    required this.email,
    required this.displayName,
    this.homeRegion,
    this.emailVerifiedAt,
    this.cached = false,
  });

  const AuthSession.cached()
      : id = '',
        email = '',
        displayName = '',
        homeRegion = null,
        emailVerifiedAt = null,
        cached = true;

  final String id;
  final String email;
  final String displayName;
  final String? homeRegion;
  final String? emailVerifiedAt;
  final bool cached;
}
