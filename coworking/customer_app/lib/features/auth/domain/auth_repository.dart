import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({required this.id, required this.email});

  final String id;
  final String email;

  @override
  List<Object> get props => [id, email];
}

abstract interface class AuthRepository {
  Stream<AppUser?> watchUser();

  /// Both throw [AppException] with a user-facing message.
  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> signOut();
}
