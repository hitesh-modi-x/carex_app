import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/result.dart';
import '../../../core/network/carex_providers.dart';
import '../data/reports_repository_impl.dart';
import '../domain/entities.dart';
import '../domain/reports_repository.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepositoryImpl(ref.watch(carexApiClientProvider)),
);

final reportsProvider = FutureProvider<Result<ReportsArchive>>(
  (ref) => ref.watch(reportsRepositoryProvider).fetchReports(),
);
