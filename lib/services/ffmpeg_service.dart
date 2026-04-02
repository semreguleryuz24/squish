import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';
import 'package:ffmpeg_kit_flutter/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter/statistics.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:async';

class FfmpegService {
  // VİDEO SIKIŞTIRMA — kalite preset'leri
  static const Map<String, Map<String, dynamic>> presets = {
    'low': {
      'label': 'Küçük Boyut',
      'crf': 35,
      'scale': '640:-2',
      'description': '~%70 küçülme · WhatsApp için ideal',
      'estimatedReduction': 0.70,
    },
    'medium': {
      'label': 'Dengeli',
      'crf': 28,
      'scale': '1280:-2',
      'description': '~%50 küçülme · Genel kullanım',
      'estimatedReduction': 0.50,
    },
    'high': {
      'label': 'Yüksek Kalite',
      'crf': 22,
      'scale': '-2:-2',
      'description': '~%30 küçülme · Kalite öncelikli',
      'estimatedReduction': 0.30,
    },
  };

  Future<String?> compressVideo({
    required String inputPath,
    required String preset,
    required Function(double progress) onProgress,
  }) async {
    final p = presets[preset]!;
    final outputPath = await _outputPath('squish_$preset');
    final crf = p['crf'] as int;
    final scale = p['scale'] as String;

    final duration = await _getDurationMs(inputPath);

    final command = '-y -i "$inputPath" '
        '-vf scale=$scale '
        '-c:v libx264 '
        '-crf $crf '
        '-preset fast '
        '-c:a aac '
        '-b:a 128k '
        '-movflags +faststart '
        '"$outputPath"';

    final completer = Completer<String?>();

    await FFmpegKit.executeAsync(
      command,
      (session) async {
        final code = await session.getReturnCode();
        if (ReturnCode.isSuccess(code)) {
          final output = File(outputPath);
          completer.complete(output.existsSync() ? outputPath : null);
        } else {
          completer.complete(null);
        }
      },
      (log) {
        // Log'dan progress hesapla
        final message = log.getMessage();
        final timeMatch =
            RegExp(r'time=(\d+):(\d+):(\d+\.\d+)').firstMatch(message);
        if (timeMatch != null && duration > 0) {
          final h = int.parse(timeMatch.group(1)!);
          final m = int.parse(timeMatch.group(2)!);
          final s = double.parse(timeMatch.group(3)!);
          final currentMs = (h * 3600 + m * 60 + s) * 1000;
          onProgress((currentMs / duration).clamp(0.0, 1.0));
        }
      },
      (Statistics statistics) {
        // Statistics callback
        if (duration > 0) {
          final time = statistics.getTime();
          if (time > 0) {
            onProgress((time / duration).clamp(0.0, 1.0));
          }
        }
      },
    );

    return completer.future;
  }

  // VİDEO KIRPMA
  Future<String?> trimVideo({
    required String inputPath,
    required Duration start,
    required Duration end,
    required Function(double) onProgress,
  }) async {
    final outputPath = await _outputPath('squish_trimmed');
    final startSec = start.inMilliseconds / 1000.0;
    final dur = (end - start).inMilliseconds / 1000.0;

    final command = '-y -ss $startSec '
        '-i "$inputPath" '
        '-t $dur '
        '-c:v copy '
        '-c:a copy '
        '"$outputPath"';

    final completer = Completer<String?>();

    await FFmpegKit.executeAsync(
      command,
      (session) async {
        final code = await session.getReturnCode();
        if (ReturnCode.isSuccess(code)) {
          completer.complete(outputPath);
        } else {
          completer.complete(null);
        }
      },
    );

    return completer.future;
  }

  // FORMAT DÖNÜŞTÜRME
  Future<String?> convertVideo({
    required String inputPath,
    required String targetFormat,
    required Function(double) onProgress,
  }) async {
    final outputPath =
        await _outputPath('squish_converted', ext: targetFormat);
    final duration = await _getDurationMs(inputPath);

    String command;
    if (targetFormat == 'gif') {
      command = '-y -i "$inputPath" '
          '-vf "scale=480:-1:flags=lanczos,fps=12" '
          '-loop 0 '
          '"$outputPath"';
    } else {
      command = '-y -i "$inputPath" '
          '-c:v libx264 -crf 23 '
          '-c:a aac '
          '"$outputPath"';
    }

    final completer = Completer<String?>();

    await FFmpegKit.executeAsync(
      command,
      (session) async {
        final code = await session.getReturnCode();
        if (ReturnCode.isSuccess(code)) {
          completer.complete(outputPath);
        } else {
          completer.complete(null);
        }
      },
      (log) {
        final message = log.getMessage();
        final timeMatch =
            RegExp(r'time=(\d+):(\d+):(\d+\.\d+)').firstMatch(message);
        if (timeMatch != null && duration > 0) {
          final h = int.parse(timeMatch.group(1)!);
          final m = int.parse(timeMatch.group(2)!);
          final s = double.parse(timeMatch.group(3)!);
          final currentMs = (h * 3600 + m * 60 + s) * 1000;
          onProgress((currentMs / duration).clamp(0.0, 1.0));
        }
      },
    );

    return completer.future;
  }

  // Video bilgilerini al
  Future<Map<String, dynamic>> getVideoInfo(String path) async {
    final info = <String, dynamic>{};
    final session = await FFprobeKit.getMediaInformation(path);
    final mediaInfo = session.getMediaInformation();
    if (mediaInfo != null) {
      info['duration'] =
          double.tryParse(mediaInfo.getDuration() ?? '0') ?? 0.0;
      info['size'] = File(path).lengthSync();
      final streams = mediaInfo.getStreams();
      if (streams.isNotEmpty) {
        final video = streams.firstWhere(
          (s) => s.getType() == 'video',
          orElse: () => streams.first,
        );
        info['width'] = video.getWidth();
        info['height'] = video.getHeight();
      }
    }
    return info;
  }

  Future<double> _getDurationMs(String path) async {
    final info = await getVideoInfo(path);
    return ((info['duration'] as double? ?? 0) * 1000);
  }

  Future<String> _outputPath(String prefix, {String ext = 'mp4'}) async {
    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${dir.path}/${prefix}_$timestamp.$ext';
  }

  Future<void> cancel() async {
    await FFmpegKit.cancel();
  }
}
