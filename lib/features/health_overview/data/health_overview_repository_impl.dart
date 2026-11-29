import '../../../core/errors/api_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/network/carex_api_client.dart';
import '../../../core/server/mock_carex_server.dart';
import '../domain/entities.dart';
import '../domain/health_overview_repository.dart';
import 'dto/health_overview_dto.dart';

class HealthOverviewRepositoryImpl implements HealthOverviewRepository {
  HealthOverviewRepositoryImpl(this._apiClient);

  final CarexApiClient _apiClient;

  @override
  Future<Result<HealthOverview>> fetchOverview() async {
    try {
      final payload = await _apiClient.get(MockCarexServer.healthOverviewPath);
      final dto = HealthOverviewDto.fromJson(payload);
      return Success(dto.toDomain());
    } on ApiException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              "We couldn't reach the Carex server. "
              'Check your connection and try again.',
          statusCode: error.statusCode,
        ),
      );
    } on FormatException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              'The health data we received was incomplete: '
              '${error.message}',
        ),
      );
    }
  }
}
