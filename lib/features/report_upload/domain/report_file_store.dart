import '../../../core/errors/result.dart';
import 'entities.dart';

abstract class ReportFileStore {
  Future<Result<String>> save(ReportDocument document);
}
