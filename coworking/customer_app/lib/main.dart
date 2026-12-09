import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'features/auth/domain/usecases.dart';
import 'features/auth/presentation/auth_cubit.dart';
import 'features/auth/presentation/auth_page.dart';
import 'features/catalog/presentation/home_page.dart';
import 'firebase_options.dart';
import 'injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  configureDependencies();
  runApp(const CustomerApp());
}

class CustomerApp extends StatelessWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => AuthCubit(GetIt.I<WatchUser>(), GetIt.I<SignIn>(), GetIt.I<Register>(), GetIt.I<SignOut>()),
        child: MaterialApp(
          title: 'Co-Working Spaces',
          theme: buildTheme(),
          home: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, s) {
              if (s.checking) return const Scaffold(body: Center(child: CircularProgressIndicator()));
              return s.user == null ? const AuthPage() : const HomePage();
            },
          ),
        ),
      );
}
