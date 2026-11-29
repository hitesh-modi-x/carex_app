import '../../../core/errors/result.dart';
import 'entities.dart';

abstract class ReportVerificationRepository {
  Future<Result<ReportVerification>> fetchVerification();
}
