import '../../../core/errors/api_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/network/carex_api_client.dart';
import '../../../core/server/mock_carex_server.dart';
import '../domain/entities.dart';
import '../domain/report_verification_repository.dart';
import 'dto/report_verification_dto.dart';

class ReportVerificationRepositoryImpl implements ReportVerificationRepository {
  ReportVerificationRepositoryImpl(this._apiClient);

  final CarexApiClient _apiClient;

  @override
  Future<Result<ReportVerification>> fetchVerification() async {
    try {
      final payload = await _apiClient.get(
        MockCarexServer.reportVerificationPath,
      );
      final dto = ReportVerificationDto.fromJson(payload);
      return Success(dto.toDomain());
    } on ApiException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              "We couldn't load this report for verification. "
              'Check your connection and try again.',
          statusCode: error.statusCode,
        ),
      );
    } on FormatException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              'The report data we received was incomplete: '
              '${error.message}',
        ),
      );
    }
  }
}
