import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app_exception.dart';
import '../domain/auth_repository.dart';
import '../domain/usecases.dart';

/// Not Equatable: every emit must reach listeners so an error can repeat.
class AuthState {
  const AuthState({this.user, this.checking = true, this.busy = false, this.error});

  final AppUser? user;

  /// True until Firebase reports the initial signed-in/out status.
  final bool checking;
  final bool busy;
  final String? error;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(WatchUser watch, this._signIn, this._register, this._signOut) : super(const AuthState()) {
    _sub = watch().listen((u) => emit(AuthState(user: u, checking: false)));
  }

  final SignIn _signIn;
  final Register _register;
  final SignOut _signOut;
  late final StreamSubscription<void> _sub;

  Future<void> submit(String email, String password, {required bool register}) async {
    emit(AuthState(checking: false, busy: true, user: state.user));
    try {
      await (register ? _register(email, password) : _signIn(email, password));
      // The user stream emits the signed-in state; nothing else to do.
    } catch (e) {
      emit(AuthState(checking: false, error: messageOf(e)));
    }
  }

  Future<void> signOut() => _signOut();

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
