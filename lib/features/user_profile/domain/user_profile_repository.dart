import '../../../core/errors/result.dart';
import 'entities.dart';

abstract class UserProfileRepository {
  Future<Result<UserProfileDetails>> fetchProfile();
}
