import 'package:hive_flutter/hive_flutter.dart';
import '../models/compression_job.dart';
import '../core/constants.dart';

class HistoryService {
  static final HistoryService _instance = HistoryService._();
  factory HistoryService() => _instance;
  HistoryService._();

  Box<CompressionJob>? _box;

  Future<void> initialize() async {
    _box = await Hive.openBox<CompressionJob>(AppConstants.historyBox);
  }

  Box<CompressionJob> get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('HistoryService not initialized');
    }
    return _box!;
  }

  Future<void> addJob(CompressionJob job) async {
    await box.put(job.id, job);
  }

  List<CompressionJob> getAllJobs() {
    final jobs = box.values.toList();
    jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return jobs;
  }

  Future<void> deleteJob(String id) async {
    await box.delete(id);
  }

  Future<void> clearAll() async {
    await box.clear();
  }

  // toplam kaydedilen boyut
  int get totalSavedBytes {
    int saved = 0;
    for (final job in box.values) {
      if (job.outputSizeBytes != null) {
        saved += (job.inputSizeBytes - job.outputSizeBytes!);
      }
    }
    return saved;
  }
}
