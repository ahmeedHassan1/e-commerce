import 'auth_repository.dart';

class WatchUser {
  const WatchUser(this._repo);
  final AuthRepository _repo;
  Stream<AppUser?> call() => _repo.watchUser();
}

class SignIn {
  const SignIn(this._repo);
  final AuthRepository _repo;
  Future<void> call(String email, String password) => _repo.signIn(email.trim(), password);
}

class Register {
  const Register(this._repo);
  final AuthRepository _repo;
  Future<void> call(String email, String password) => _repo.register(email.trim(), password);
}

class SignOut {
  const SignOut(this._repo);
  final AuthRepository _repo;
  Future<void> call() => _repo.signOut();
}
