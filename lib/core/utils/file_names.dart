String buildStoredFileName({
  required DateTime savedAt,
  required String originalName,
}) {
  final timestamp =
      '${savedAt.year.toString().padLeft(4, '0')}'
      '${savedAt.month.toString().padLeft(2, '0')}'
      '${savedAt.day.toString().padLeft(2, '0')}_'
      '${savedAt.hour.toString().padLeft(2, '0')}'
      '${savedAt.minute.toString().padLeft(2, '0')}'
      '${savedAt.second.toString().padLeft(2, '0')}';

  final trimmed = originalName.trim();
  final sanitized = trimmed.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
  final withoutLeading = sanitized.replaceFirst(RegExp(r'^[._]+'), '');
  var safeName = withoutLeading.isEmpty ? 'report' : withoutLeading;

  if (safeName.length > _maxFileNameLength) {
    final extension = fileExtension(safeName);
    final suffix = extension.isEmpty ? '' : '.$extension';
    final baseLength = _maxFileNameLength - suffix.length;
    safeName = '${safeName.substring(0, baseLength)}$suffix';
  }

  return '${timestamp}_$safeName';
}

const int _maxFileNameLength = 120;

String formatFileSize(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }

  final kilobytes = bytes / 1024;
  if (kilobytes < 1024) {
    return '${_trim(kilobytes)} KB';
  }

  final megabytes = kilobytes / 1024;
  return '${_trim(megabytes)} MB';
}

String _trim(double value) {
  return value >= 10 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
}

String fileExtension(String fileName) {
  final dot = fileName.lastIndexOf('.');
  if (dot < 0 || dot == fileName.length - 1) {
    return '';
  }
  return fileName.substring(dot + 1).toLowerCase();
}
