import '../../../core/errors/result.dart';
import 'entities.dart';

abstract class ReportDetailsRepository {
  Future<Result<ReportDetails>> fetchDetails();
}
