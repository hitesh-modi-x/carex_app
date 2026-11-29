import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/result.dart';
import '../../../core/network/carex_providers.dart';
import '../data/report_verification_repository_impl.dart';
import '../domain/entities.dart';
import '../domain/report_verification_repository.dart';

final reportVerificationRepositoryProvider =
    Provider<ReportVerificationRepository>(
      (ref) =>
          ReportVerificationRepositoryImpl(ref.watch(carexApiClientProvider)),
    );

final reportVerificationProvider = FutureProvider<Result<ReportVerification>>(
  (ref) => ref.watch(reportVerificationRepositoryProvider).fetchVerification(),
);
