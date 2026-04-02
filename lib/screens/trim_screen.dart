import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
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

class TrimScreen extends StatefulWidget {
  const TrimScreen({super.key});
  @override
  State<TrimScreen> createState() => _TrimScreenState();
}

class _TrimScreenState extends State<TrimScreen> {
  final _ffmpeg = FfmpegService();
  final _picker = ImagePicker();
  String? _videoPath;
  String? _videoName;
  int _videoSizeBytes = 0;
  int _videoDurationMs = 0;
  VideoPlayerController? _controller;
  double _startPct = 0.0;
  double _endPct = 1.0;
  bool _isProcessing = false;
  double _progress = 0.0;
  String? _outputPath;
  int? _outputSize;
  bool _isDone = false;

  @override
  void dispose() { _controller?.dispose(); super.dispose(); }

  Duration get _startTime => Duration(milliseconds: (_videoDurationMs * _startPct).round());
  Duration get _endTime => Duration(milliseconds: (_videoDurationMs * _endPct).round());
  Duration get _selDuration => _endTime - _startTime;

  Future<void> _pick() async {
    final f = await _picker.pickVideo(source: ImageSource.gallery);
    if (f == null) return;
    final vf = File(f.path);
    final sz = await vf.length();
    final info = await _ffmpeg.getVideoInfo(f.path);
    _controller?.dispose();
    _controller = VideoPlayerController.file(vf);
    await _controller!.initialize();
    setState(() {
      _videoPath = f.path; _videoName = f.name; _videoSizeBytes = sz;
      _videoDurationMs = ((info['duration'] as double? ?? 0) * 1000).round();
      _startPct = 0.0; _endPct = 1.0; _isDone = false;
    });
  }

  Future<void> _trim() async {
    if (_videoPath == null) return;
    if (!PurchaseService().isPro) {
      final box = await Hive.openBox(AppConstants.settingsBox);
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final ld = box.get('op_date', defaultValue: '');
      int c = ld == today ? box.get('op_count', defaultValue: 0) : 0;
      if (c >= AppConstants.freeOpsPerDay) { _showLimit(); return; }
      await box.put('op_date', today); await box.put('op_count', c + 1);
    }
    setState(() { _isProcessing = true; _progress = 0; });
    try {
      final out = await _ffmpeg.trimVideo(inputPath: _videoPath!, start: _startTime, end: _endTime,
        onProgress: (p) { if (mounted) setState(() => _progress = p); });
      if (out != null) {
        final s = await File(out).length();
        await HistoryService().addJob(CompressionJob(
          id: DateTime.now().millisecondsSinceEpoch.toString(), createdAt: DateTime.now(),
          inputPath: _videoPath!, inputName: _videoName ?? 'video', inputSizeBytes: _videoSizeBytes,
          inputDurationMs: _videoDurationMs, outputPath: out, outputSizeBytes: s,
          jobType: 'trim', status: 'done', preset: 'custom'));
        setState(() { _outputPath = out; _outputSize = s; _isDone = true; _isProcessing = false; });
      } else { setState(() => _isProcessing = false); }
    } catch (_) { setState(() => _isProcessing = false); }
  }

  void _showLimit() {
    showDialog(context: context, builder: (c) => AlertDialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppTheme.border)),
      title: const Text('Günlük limit doldu'), content: const Text('3 hakkını kullandın.', style: TextStyle(color: AppTheme.textSecondary)),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tamam')),
        ElevatedButton(onPressed: () { Navigator.pop(c); Navigator.pushNamed(c, '/paywall'); },
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentYellow, foregroundColor: Colors.black), child: const Text('Pro\'ya Geç'))],
    ));
  }

  String _fmtDur(Duration d) { final m = d.inMinutes; final s = d.inSeconds % 60; return '$m:${s.toString().padLeft(2, '0')}'; }
  String _fmtSize(int b) { if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(1)} KB'; return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB'; }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kırp'), leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: () => Navigator.pop(context))),
      body: Stack(children: [
        SingleChildScrollView(physics: const BouncingScrollPhysics(), padding: const EdgeInsets.all(20),
          child: _isDone ? _result() : _content()),
        if (_isProcessing) CompressionProgress(progress: _progress, statusText: 'Kırpılıyor...', accentColor: AppTheme.accentBlue,
          onCancel: () async { await _ffmpeg.cancel(); setState(() => _isProcessing = false); }),
      ]),
    );
  }

  Widget _content() {
    if (_videoPath == null) {
      return Column(children: [const SizedBox(height: 40),
        VideoDropZone(onTap: _pick, accentColor: AppTheme.accentBlue).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1)]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(borderRadius: BorderRadius.circular(18), child: AspectRatio(
        aspectRatio: _controller?.value.aspectRatio ?? 16 / 9,
        child: Stack(children: [
          if (_controller != null && _controller!.value.isInitialized)
            GestureDetector(onTap: () { setState(() { _controller!.value.isPlaying ? _controller!.pause() : _controller!.play(); }); },
              child: VideoPlayer(_controller!))
          else Container(color: AppTheme.surface),
          Positioned.fill(child: Center(child: AnimatedOpacity(duration: const Duration(milliseconds: 200),
            opacity: _controller != null && !_controller!.value.isPlaying ? 1.0 : 0.0,
            child: Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.black.withAlpha(120), shape: BoxShape.circle),
              child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32))))),
        ]))),
      const SizedBox(height: 20),
      _label('ZAMAN ÇİZELGESİ'),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20), decoration: BoxDecoration(
        color: AppTheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.border, width: 0.5)),
        child: Column(children: [
          SliderTheme(data: SliderThemeData(activeTrackColor: AppTheme.accentBlue, inactiveTrackColor: AppTheme.border,
            thumbColor: Colors.white, overlayColor: AppTheme.accentBlue.withAlpha(30), trackHeight: 6,
            rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 10)),
            child: RangeSlider(values: RangeValues(_startPct, _endPct), onChanged: (v) {
              setState(() { _startPct = v.start; _endPct = v.end; });
              _controller?.seekTo(Duration(milliseconds: (_videoDurationMs * v.start).round()));
            }, activeColor: AppTheme.accentBlue)),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('0:00', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary.withAlpha(120))),
            Text(_fmtDur(Duration(milliseconds: _videoDurationMs)), style: TextStyle(fontSize: 11, color: AppTheme.textSecondary.withAlpha(120))),
          ])),
        ])),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
        color: AppTheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border, width: 0.5)),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _timeCol('Başlangıç', _fmtDur(_startTime), null),
          Container(width: 1, height: 36, color: AppTheme.border),
          _timeCol('Bitiş', _fmtDur(_endTime), null),
          Container(width: 1, height: 36, color: AppTheme.border),
          _timeCol('Süre', _fmtDur(_selDuration), AppTheme.accentBlue),
        ])),
      const SizedBox(height: 32),
      ElevatedButton(onPressed: _trim, style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentBlue),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
          Icon(Icons.content_cut_rounded, size: 20), SizedBox(width: 10), Text('Kırp')])),
      const SizedBox(height: 16),
      Center(child: TextButton(onPressed: _pick, child: const Text('Farklı video seç', style: TextStyle(color: AppTheme.textSecondary)))),
    ]);
  }

  Widget _timeCol(String label, String value, Color? color) => Column(children: [
    Text(label, style: TextStyle(fontSize: 11, color: AppTheme.textSecondary.withAlpha(150))),
    const SizedBox(height: 4),
    Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: color)),
  ]);

  Widget _label(String t) => Row(children: [
    Container(width: 3, height: 14, decoration: BoxDecoration(color: AppTheme.accentBlue, borderRadius: BorderRadius.circular(2))),
    const SizedBox(width: 8),
    Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary.withAlpha(180), letterSpacing: 1.5)),
  ]);

  Widget _result() => Column(children: [const SizedBox(height: 40),
    ResultCard(inputSize: _fmtSize(_videoSizeBytes), outputSize: _fmtSize(_outputSize ?? 0),
      compressionRatio: _videoSizeBytes > 0 ? ((_videoSizeBytes - (_outputSize ?? 0)) / _videoSizeBytes * 100) : 0,
      outputPath: _outputPath ?? '', accentColor: AppTheme.accentBlue),
    const SizedBox(height: 24),
    OutlinedButton(onPressed: () { setState(() { _isDone = false; _videoPath = null; _controller?.dispose(); _controller = null; }); },
      child: const Text('Yeni Video')),
  ]);
}
