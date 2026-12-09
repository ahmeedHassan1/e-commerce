/// A failure whose message is safe to show to the customer.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

String messageOf(Object e) => e is AppException ? e.message : 'Something went wrong. Please try again.';
