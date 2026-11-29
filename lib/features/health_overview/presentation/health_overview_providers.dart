import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/result.dart';
import '../../../core/network/carex_api_client.dart';
import '../../../core/server/mock_carex_server.dart';
import '../data/health_overview_repository_impl.dart';
import '../domain/entities.dart';
import '../domain/health_overview_repository.dart';

final mockCarexServerProvider = Provider<MockCarexServer>(
  (ref) => MockCarexServer(),
);

final carexApiClientProvider = Provider<CarexApiClient>((ref) {
  return MockCarexApiClient(server: ref.watch(mockCarexServerProvider));
});

final healthOverviewRepositoryProvider = Provider<HealthOverviewRepository>(
  (ref) => HealthOverviewRepositoryImpl(ref.watch(carexApiClientProvider)),
);

final healthOverviewProvider = FutureProvider<Result<HealthOverview>>(
  (ref) => ref.watch(healthOverviewRepositoryProvider).fetchOverview(),
);
