import '../../../core/errors/api_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/network/carex_api_client.dart';
import '../../../core/server/mock_carex_server.dart';
import '../domain/entities.dart';
import '../domain/reports_repository.dart';
import 'dto/reports_dto.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this._apiClient);

  final CarexApiClient _apiClient;

  @override
  Future<Result<ReportsArchive>> fetchReports() async {
    try {
      final payload = await _apiClient.get(MockCarexServer.reportsPath);
      final dto = ReportsArchiveDto.fromJson(payload);
      return Success(dto.toDomain());
    } on ApiException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              "We couldn't load your clinical dossiers. "
              'Check your connection and try again.',
          statusCode: error.statusCode,
        ),
      );
    } on FormatException catch (error) {
      return ResultFailure(
        AppFailure(
          message: 'The report archive was incomplete: ${error.message}',
        ),
      );
    }
  }
}
