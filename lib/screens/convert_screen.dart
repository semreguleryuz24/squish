import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:io';
import '../core/theme.dart';
import '../core/constants.dart';
import '../services/ffmpeg_service.dart';
import '../services/history_service.dart';
import '../services/purchase_service.dart';
import '../widgets/video_drop_zone.dart';
import '../widgets/compression_progress.dart';
import '../widgets/result_card.dart';
import '../models/compression_job.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ConvertScreen extends StatefulWidget {
  const ConvertScreen({super.key});
  @override
  State<ConvertScreen> createState() => _ConvertScreenState();
}

class _ConvertScreenState extends State<ConvertScreen> {
  final _ffmpeg = FfmpegService();
  final _picker = ImagePicker();
  String? _videoPath;
  String? _videoName;
  int _videoSizeBytes = 0;
  int _videoDurationMs = 0;
  String _targetFormat = 'mp4';
  bool _isProcessing = false;
  double _progress = 0.0;
  String? _outputPath;
  int? _outputSize;
  bool _isDone = false;

  final _formats = [
    {'key': 'mp4', 'label': 'MP4', 'desc': 'En uyumlu', 'icon': Icons.play_circle_outline_rounded, 'color': AppTheme.accentOrange},
    {'key': 'mov', 'label': 'MOV', 'desc': 'Apple cihazlar', 'icon': Icons.apple_rounded, 'color': AppTheme.accentBlue},
    {'key': 'mkv', 'label': 'MKV', 'desc': 'Yüksek kalite', 'icon': Icons.high_quality_rounded, 'color': AppTheme.accentPurple},
    {'key': 'gif', 'label': 'GIF', 'desc': 'Animasyon', 'icon': Icons.gif_rounded, 'color': AppTheme.accentGreen},
  ];

  Future<void> _pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null) return;
    final f = File(file.path);
    final size = await f.length();
    final info = await _ffmpeg.getVideoInfo(file.path);
    setState(() {
      _videoPath = file.path;
      _videoName = file.name;
      _videoSizeBytes = size;
      _videoDurationMs = ((info['duration'] as double? ?? 0) * 1000).round();
      _isDone = false;
    });
  }

  Future<void> _convert() async {
    if (_videoPath == null) return;
    if (!PurchaseService().isPro) {
      final box = await Hive.openBox(AppConstants.settingsBox);
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final lastDate = box.get('op_date', defaultValue: '');
      int count = lastDate == today ? box.get('op_count', defaultValue: 0) : 0;
      if (count >= AppConstants.freeOpsPerDay) { _showLimit(); return; }
      await box.put('op_date', today);
      await box.put('op_count', count + 1);
    }
    setState(() { _isProcessing = true; _progress = 0.0; });
    try {
      final output = await _ffmpeg.convertVideo(
        inputPath: _videoPath!, targetFormat: _targetFormat,
        onProgress: (p) { if (mounted) setState(() => _progress = p); },
      );
      if (output != null) {
        final s = await File(output).length();
        await HistoryService().addJob(CompressionJob(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          createdAt: DateTime.now(), inputPath: _videoPath!, inputName: _videoName ?? 'video',
          inputSizeBytes: _videoSizeBytes, inputDurationMs: _videoDurationMs,
          outputPath: output, outputSizeBytes: s, jobType: 'convert', status: 'done', preset: _targetFormat,
        ));
        setState(() { _outputPath = output; _outputSize = s; _isDone = true; _isProcessing = false; });
      } else {
        setState(() => _isProcessing = false);
      }
    } catch (_) { setState(() => _isProcessing = false); }
  }

  void _showLimit() {
    showDialog(context: context, builder: (c) => AlertDialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppTheme.border)),
      title: const Text('Günlük limit doldu', style: TextStyle(fontWeight: FontWeight.w700)),
      content: const Text('Bugünkü 3 işlem hakkını kullandın.', style: TextStyle(color: AppTheme.textSecondary)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tamam')),
        ElevatedButton(
          onPressed: () { Navigator.pop(c); Navigator.pushNamed(c, '/paywall'); },
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentYellow, foregroundColor: Colors.black),
          child: const Text('Pro\'ya Geç'),
        ),
      ],
    ));
  }

  String _fmtSize(int b) {
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(1)} KB';
    return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dönüştür'), leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: () => Navigator.pop(context),
      )),
      body: Stack(children: [
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(), padding: const EdgeInsets.all(20),
          child: _isDone ? _buildResult() : _buildContent(),
        ),
        if (_isProcessing) CompressionProgress(
          progress: _progress, statusText: 'Dönüştürülüyor...', accentColor: AppTheme.accentGreen,
          onCancel: () async { await _ffmpeg.cancel(); setState(() => _isProcessing = false); },
        ),
      ]),
    );
  }

  Widget _buildContent() {
    if (_videoPath == null) {
      return Column(children: [
        const SizedBox(height: 40),
        VideoDropZone(onTap: _pickVideo, accentColor: AppTheme.accentGreen)
            .animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Video info
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border, width: 0.5)),
        child: Row(children: [
          Icon(Icons.video_file_rounded, color: AppTheme.accentGreen, size: 28),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_videoName ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(_fmtSize(_videoSizeBytes), style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          ])),
          TextButton(onPressed: _pickVideo, child: const Text('Değiştir', style: TextStyle(fontSize: 13, color: AppTheme.accentGreen))),
        ]),
      ),
      const SizedBox(height: 24),
      _buildLabel('FORMAT SEÇ'),
      const SizedBox(height: 14),
      // Format grid
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
        children: _formats.asMap().entries.map((e) {
          final i = e.key; final f = e.value;
          final sel = f['key'] == _targetFormat;
          final color = f['color'] as Color;
          return GestureDetector(
            onTap: () => setState(() => _targetFormat = f['key'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: sel ? color.withAlpha(15) : AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: sel ? color.withAlpha(100) : AppTheme.border, width: sel ? 1.5 : 0.5),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(f['icon'] as IconData, color: sel ? color : AppTheme.textTertiary, size: 24),
                const SizedBox(height: 8),
                Text(f['label'] as String, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: sel ? color : AppTheme.textPrimary)),
                Text(f['desc'] as String, style: TextStyle(fontSize: 11, color: AppTheme.textSecondary.withAlpha(150))),
              ]),
            ),
          ).animate(delay: (i * 80).ms).fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95));
        }).toList(),
      ),
      const SizedBox(height: 32),
      ElevatedButton(
        onPressed: _convert,
        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGreen),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
          Icon(Icons.swap_horiz_rounded, size: 20), SizedBox(width: 10), Text('Dönüştür'),
        ]),
      ),
    ]);
  }

  Widget _buildLabel(String t) => Row(children: [
    Container(width: 3, height: 14, decoration: BoxDecoration(color: AppTheme.accentGreen, borderRadius: BorderRadius.circular(2))),
    const SizedBox(width: 8),
    Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary.withAlpha(180), letterSpacing: 1.5)),
  ]);

  Widget _buildResult() => Column(children: [
    const SizedBox(height: 40),
    ResultCard(inputSize: _fmtSize(_videoSizeBytes), outputSize: _fmtSize(_outputSize ?? 0),
      compressionRatio: _videoSizeBytes > 0 ? ((_videoSizeBytes - (_outputSize ?? 0)) / _videoSizeBytes * 100) : 0,
      outputPath: _outputPath ?? '', accentColor: AppTheme.accentGreen),
    const SizedBox(height: 24),
    OutlinedButton(onPressed: () { setState(() { _isDone = false; _videoPath = null; }); }, child: const Text('Yeni Video')),
  ]);
}
