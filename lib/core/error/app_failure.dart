/// A failure that can be shown to people. Decisions use [status] and [code].
class AppFailure implements Exception {
  const AppFailure({
    required this.status,
    required this.code,
    required this.message,
    this.details = const {},
  });

  const AppFailure.offline()
    : this(
        status: 0,
        code: 'OFFLINE',
        message:
            'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo.',
      );

  const AppFailure.unexpected([int status = -1])
    : this(
        status: status,
        code: 'UNEXPECTED',
        message:
            'Algo falló de nuestro lado. Inténtalo de nuevo en unos minutos.',
      );

  final int status;
  final String code;
  final String message;
  final Map<String, String> details;

  /// Only failures that can heal by themselves are repeated.
  bool get canRetry => status == 0 || status >= 500;

  static String messageOf(Object error) => error is AppFailure
      ? error.message
      : const AppFailure.unexpected().message;

  @override
  String toString() => 'AppFailure($status, $code)';
}
