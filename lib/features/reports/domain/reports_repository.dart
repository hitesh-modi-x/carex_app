import '../../../core/errors/result.dart';
import 'entities.dart';

abstract class ReportsRepository {
  Future<Result<ReportsArchive>> fetchReports();
}
