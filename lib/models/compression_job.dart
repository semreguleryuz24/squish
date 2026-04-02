import 'package:hive_flutter/hive_flutter.dart';

part 'compression_job.g.dart';

@HiveType(typeId: 0)
class CompressionJob extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime createdAt;

  @HiveField(2)
  final String inputPath;

  @HiveField(3)
  final String inputName;

  @HiveField(4)
  final int inputSizeBytes;

  @HiveField(5)
  final int inputDurationMs;

  @HiveField(6)
  String? outputPath;

  @HiveField(7)
  int? outputSizeBytes;

  @HiveField(8)
  final String jobType; // 'compress', 'trim', 'convert'

  @HiveField(9)
  String status; // 'done', 'failed'

  @HiveField(10)
  final String preset; // 'low', 'medium', 'high', 'custom'

  CompressionJob({
    required this.id,
    required this.createdAt,
    required this.inputPath,
    required this.inputName,
    required this.inputSizeBytes,
    required this.inputDurationMs,
    this.outputPath,
    this.outputSizeBytes,
    required this.jobType,
    required this.status,
    required this.preset,
  });

  double get compressionRatio {
    if (outputSizeBytes == null || inputSizeBytes == 0) return 0;
    return ((inputSizeBytes - outputSizeBytes!) / inputSizeBytes * 100);
  }

  String get formattedInputSize => _formatSize(inputSizeBytes);
  String get formattedOutputSize =>
      outputSizeBytes != null ? _formatSize(outputSizeBytes!) : '-';

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String get jobTypeLabel {
    switch (jobType) {
      case 'compress':
        return 'Sıkıştırma';
      case 'trim':
        return 'Kırpma';
      case 'convert':
        return 'Dönüştürme';
      default:
        return jobType;
    }
  }
}
