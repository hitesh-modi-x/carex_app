import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/errors/result.dart';
import '../../../core/utils/file_names.dart';
import '../domain/entities.dart';

abstract class ReportPicker {
  Future<Result<ReportDocument?>> pick({required ReportSource source});
}

class PlatformReportPicker implements ReportPicker {
  PlatformReportPicker({
    ImagePicker? imagePicker,
    DateTime Function()? clock,
    this.maxFileBytes = 50 * 1024 * 1024,
  }) : _imagePicker = imagePicker ?? ImagePicker(),
       _clock = clock ?? DateTime.now;

  static const List<String> allowedExtensions = <String>[
    'pdf',
    'jpg',
    'jpeg',
    'png',
    'dcm',
    'tif',
    'tiff',
  ];

  final ImagePicker _imagePicker;
  final DateTime Function() _clock;
  final int maxFileBytes;

  @override
  Future<Result<ReportDocument?>> pick({required ReportSource source}) async {
    try {
      return switch (source) {
        ReportSource.camera || ReportSource.gallery => _pickImage(source),
        ReportSource.document => _pickDocument(),
      };
    } on PlatformException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              error.message ??
              'The device could not open the report picker right now.',
        ),
      );
    } on FileSystemException catch (error) {
      return ResultFailure(
        AppFailure(
          message: 'The selected file could not be read. ${error.message}',
        ),
      );
    }
  }

  Future<Result<ReportDocument?>> _pickImage(ReportSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source == ReportSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      imageQuality: 95,
    );
    if (picked == null) {
      return const Success(null);
    }

    final bytes = await picked.readAsBytes();
    return Success(
      ReportDocument(
        fileName: _imageFileName(picked),
        bytes: bytes,
        source: source,
        capturedAt: _clock(),
      ),
    );
  }

  Future<Result<ReportDocument?>> _pickDocument() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (files.isEmpty) {
      return const Success(null);
    }

    final picked = files.single;
    final length = await picked.length();
    if (length != null && length > maxFileBytes) {
      return ResultFailure(
        AppFailure(
          message:
              'That file is ${formatFileSize(length)}. Reports are limited to '
              '${formatFileSize(maxFileBytes)}.',
        ),
      );
    }

    final bytes = await picked.readAsBytes();
    return Success(
      ReportDocument(
        fileName: picked.name,
        bytes: bytes,
        source: ReportSource.document,
        capturedAt: _clock(),
      ),
    );
  }

  String _imageFileName(XFile file) {
    final name = file.name;
    if (name.contains('.')) {
      return name;
    }
    final stamp = _clock().millisecondsSinceEpoch;
    return 'scan_$stamp.jpg';
  }
}
