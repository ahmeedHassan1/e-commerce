import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import 'core/booking_notifier.dart';
import 'features/bookings/data/booking_repository_impl.dart';
import 'features/bookings/domain/booking_repository.dart';
import 'features/bookings/domain/usecases.dart';
import 'features/bookings/presentation/bookings_cubit.dart';
import 'features/categories/data/category_repository_impl.dart';
import 'features/categories/domain/category_repository.dart';
import 'features/categories/domain/usecases.dart';
import 'features/categories/presentation/categories_cubit.dart';
import 'features/spaces/data/geolocator_location_provider.dart';
import 'features/spaces/data/space_repository_impl.dart';
import 'features/spaces/domain/space_repository.dart';
import 'features/spaces/domain/usecases.dart';
import 'features/spaces/presentation/add_space_cubit.dart';
import 'features/spaces/presentation/spaces_cubit.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  getIt
    ..registerSingleton(FirebaseFirestore.instance)
    ..registerSingleton(BookingNotifier())
    // data
    ..registerLazySingleton<CategoryRepository>(() => CategoryRepositoryImpl(getIt()))
    ..registerLazySingleton<SpaceRepository>(() => SpaceRepositoryImpl(getIt()))
    ..registerLazySingleton<BookingRepository>(() => BookingRepositoryImpl(getIt()))
    ..registerLazySingleton<LocationProvider>(GeolocatorLocationProvider.new)
    // use cases
    ..registerFactory(() => WatchCategories(getIt()))
    ..registerFactory(() => AddCategory(getIt()))
    ..registerFactory(() => RemoveCategory(getIt()))
    ..registerFactory(() => WatchSpaces(getIt()))
    ..registerFactory(() => AddSpace(getIt()))
    ..registerFactory(() => RemoveSpace(getIt()))
    ..registerFactory(() => GetCurrentLocation(getIt()))
    ..registerFactory(() => WatchSpaceBookings(getIt()))
    ..registerFactory(() => WatchNewBookings(getIt()))
    // cubits
    ..registerFactory(() => CategoriesCubit(getIt(), getIt(), getIt()))
    ..registerFactoryParam<SpacesCubit, String, void>((categoryId, _) => SpacesCubit(getIt(), getIt(), categoryId))
    ..registerFactoryParam<AddSpaceCubit, String, void>((categoryId, _) => AddSpaceCubit(getIt(), getIt(), categoryId))
    ..registerFactoryParam<BookingsCubit, String, void>((spaceId, _) => BookingsCubit(getIt(), spaceId));
}
