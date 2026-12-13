import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/result.dart';
import '../../../core/network/carex_providers.dart';
import '../data/patients_repository_impl.dart';
import '../domain/entities.dart';
import '../domain/patients_repository.dart';

final patientsRepositoryProvider = Provider<PatientsRepository>(
  (ref) => PatientsRepositoryImpl(ref.watch(carexApiClientProvider)),
);

final patientsProvider = FutureProvider<Result<PatientsDirectory>>(
  (ref) => ref.watch(patientsRepositoryProvider).fetchPatients(),
);
