import '../../../core/errors/api_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/network/carex_api_client.dart';
import '../../../core/server/mock_carex_server.dart';
import '../domain/entities.dart';
import '../domain/user_profile_repository.dart';
import 'dto/user_profile_dto.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  UserProfileRepositoryImpl(this._apiClient);

  final CarexApiClient _apiClient;

  @override
  Future<Result<UserProfileDetails>> fetchProfile() async {
    try {
      final payload = await _apiClient.get(MockCarexServer.userProfilePath);
      final dto = UserProfileDetailsDto.fromJson(payload);
      return Success(dto.toDomain());
    } on ApiException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              "We couldn't load your profile right now. "
              'Check your connection and try again.',
          statusCode: error.statusCode,
        ),
      );
    } on FormatException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              'The profile data we received was incomplete: '
              '${error.message}',
        ),
      );
    }
  }
}
