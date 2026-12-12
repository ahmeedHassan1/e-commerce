import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coworking_shared/coworking_shared.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import 'features/auth/data/firebase_auth_repository.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/domain/usecases.dart';
import 'features/booking/data/booking_repository_impl.dart';
import 'features/booking/data/fcm_vendor_notifier.dart';
import 'features/booking/domain/booking_repository.dart';
import 'features/booking/domain/usecases.dart';
import 'features/booking/domain/vendor_notifier.dart';
import 'features/booking/presentation/booking_cubit.dart';
import 'features/catalog/data/catalog_repository_impl.dart';
import 'features/catalog/domain/catalog_repository.dart';
import 'features/catalog/domain/usecases.dart';
import 'features/catalog/presentation/categories_cubit.dart';
import 'features/catalog/presentation/spaces_cubit.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  getIt
    ..registerSingleton(FirebaseFirestore.instance)
    ..registerSingleton(FirebaseAuth.instance)
    // data
    ..registerLazySingleton<AuthRepository>(() => FirebaseAuthRepository(getIt()))
    ..registerLazySingleton<CatalogRepository>(() => CatalogRepositoryImpl(getIt()))
    ..registerLazySingleton<BookingRepository>(() => BookingRepositoryImpl(getIt()))
    ..registerLazySingleton<VendorNotifier>(FcmVendorNotifier.new)
    // use cases
    ..registerFactory(() => WatchUser(getIt()))
    ..registerFactory(() => SignIn(getIt()))
    ..registerFactory(() => Register(getIt()))
    ..registerFactory(() => SignOut(getIt()))
    ..registerFactory(() => WatchCategories(getIt()))
    ..registerFactory(() => WatchSpaces(getIt()))
    ..registerFactory(() => WatchDayBookings(getIt()))
    ..registerFactory(() => PlaceBooking(getIt(), getIt()))
    // cubits
    ..registerFactory(() => CategoriesCubit(getIt()))
    ..registerFactoryParam<SpacesCubit, String?, void>((categoryId, _) => SpacesCubit(getIt(), categoryId))
    ..registerFactoryParam<BookingCubit, Space, AppUser>((space, user) => BookingCubit(getIt(), getIt(), space, user));
}
