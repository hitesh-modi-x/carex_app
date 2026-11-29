import '../../../core/errors/api_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/network/carex_api_client.dart';
import '../../../core/server/mock_carex_server.dart';
import '../domain/entities.dart';
import '../domain/report_details_repository.dart';
import 'dto/report_details_dto.dart';

class ReportDetailsRepositoryImpl implements ReportDetailsRepository {
  ReportDetailsRepositoryImpl(this._apiClient);

  final CarexApiClient _apiClient;

  @override
  Future<Result<ReportDetails>> fetchDetails() async {
    try {
      final payload = await _apiClient.get(MockCarexServer.reportDetailsPath);
      final dto = ReportDetailsDto.fromJson(payload);
      return Success(dto.toDomain());
    } on ApiException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              "We couldn't load this report's details. "
              'Check your connection and try again.',
          statusCode: error.statusCode,
        ),
      );
    } on FormatException catch (error) {
      return ResultFailure(
        AppFailure(
          message: 'The report details were incomplete: ${error.message}',
        ),
      );
    }
  }
}
