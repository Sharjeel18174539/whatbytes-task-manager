/// Thrown by data sources. Converted to [Failure]s by repositories.
class ServerException implements Exception {
  const ServerException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
