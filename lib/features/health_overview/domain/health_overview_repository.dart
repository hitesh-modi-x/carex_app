import '../../../core/errors/result.dart';
import 'entities.dart';

abstract interface class HealthOverviewRepository {
  Future<Result<HealthOverview>> fetchOverview();
}
