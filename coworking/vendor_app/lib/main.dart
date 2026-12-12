import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'core/booking_notifier.dart';
import 'core/theme.dart';
import 'features/bookings/domain/usecases.dart';
import 'features/categories/presentation/categories_page.dart';
import 'firebase_options.dart';
import 'injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  configureDependencies();

  final notifier = getIt<BookingNotifier>();
  await notifier.init();
  // Lives as long as the app process, so it is never cancelled.
  // Backgrounded, the FCM push is what alerts the vendor; showing this one too would duplicate it.
  getIt<WatchNewBookings>()().where((_) => WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed).listen(notifier.show);

  runApp(const VendorApp());
}

class VendorApp extends StatelessWidget {
  const VendorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Co-Working Vendor',
        theme: buildTheme(),
        home: const CategoriesPage(),
      );
}
