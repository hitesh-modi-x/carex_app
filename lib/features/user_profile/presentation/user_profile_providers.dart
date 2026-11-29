import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/result.dart';
import '../../../core/network/carex_providers.dart';
import '../data/user_profile_repository_impl.dart';
import '../domain/entities.dart';
import '../domain/user_profile_repository.dart';

final userProfileRepositoryProvider = Provider<UserProfileRepository>(
  (ref) => UserProfileRepositoryImpl(ref.watch(carexApiClientProvider)),
);

final userProfileProvider = FutureProvider<Result<UserProfileDetails>>(
  (ref) => ref.watch(userProfileRepositoryProvider).fetchProfile(),
);
