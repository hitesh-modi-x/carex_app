import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/result.dart';
import '../../../core/network/carex_providers.dart';
import '../data/report_details_repository_impl.dart';
import '../domain/entities.dart';
import '../domain/report_details_repository.dart';

final reportDetailsRepositoryProvider = Provider<ReportDetailsRepository>(
  (ref) => ReportDetailsRepositoryImpl(ref.watch(carexApiClientProvider)),
);

final reportDetailsProvider = FutureProvider<Result<ReportDetails>>(
  (ref) => ref.watch(reportDetailsRepositoryProvider).fetchDetails(),
);
