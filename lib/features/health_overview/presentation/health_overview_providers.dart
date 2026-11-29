import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/result.dart';
import '../../../core/network/carex_providers.dart';
import '../data/health_overview_repository_impl.dart';
import '../domain/entities.dart';
import '../domain/health_overview_repository.dart';

export '../../../core/network/carex_providers.dart'
    show carexApiClientProvider, mockCarexServerProvider;

final healthOverviewRepositoryProvider = Provider<HealthOverviewRepository>(
  (ref) => HealthOverviewRepositoryImpl(ref.watch(carexApiClientProvider)),
);

final healthOverviewProvider = FutureProvider<Result<HealthOverview>>(
  (ref) => ref.watch(healthOverviewRepositoryProvider).fetchOverview(),
);
