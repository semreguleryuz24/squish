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
import '../services/ad_service.dart';
import '../widgets/video_drop_zone.dart';
import '../widgets/quality_selector.dart';
import '../widgets/before_after_bar.dart';
import '../widgets/compression_progress.dart';
import '../widgets/result_card.dart';
import '../models/compression_job.dart';
import 'package:hive_flutter/hive_flutter.dart';

class CompressScreen extends StatefulWidget {
  const CompressScreen({super.key});

  @override
  State<CompressScreen> createState() => _CompressScreenState();
}

class _CompressScreenState extends State<CompressScreen> {
  final _ffmpegService = FfmpegService();
  final _picker = ImagePicker();

  // State
  String? _videoPath;
  String? _videoName;
  int _videoSizeBytes = 0;
  int _videoDurationMs = 0;
  int? _videoWidth;
  int? _videoHeight;
  VideoPlayerController? _videoController;
  String _selectedPreset = 'medium';
  bool _isProcessing = false;
  double _progress = 0.0;
  String? _outputPath;
  int? _outputSize;
  bool _isDone = false;

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null) return;

    final videoFile = File(file.path);
    final size = await videoFile.length();
    final info = await _ffmpegService.getVideoInfo(file.path);

    _videoController?.dispose();
    _videoController = VideoPlayerController.file(videoFile);
    await _videoController!.initialize();

    setState(() {
      _videoPath = file.path;
      _videoName = file.name;
      _videoSizeBytes = size;
      _videoDurationMs = ((info['duration'] as double? ?? 0) * 1000).round();
      _videoWidth = info['width'] as int?;
      _videoHeight = info['height'] as int?;
      _isDone = false;
      _outputPath = null;
      _outputSize = null;
    });
  }

  Future<void> _compress() async {
    if (_videoPath == null) return;

    // Check limits
    final canProcess = await _canProcess();
    if (!canProcess) {
      _showLimitDialog();
      return;
    }

    setState(() {
      _isProcessing = true;
      _progress = 0.0;
    });

    try {
      final output = await _ffmpegService.compressVideo(
        inputPath: _videoPath!,
        preset: _selectedPreset,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );

      if (output != null) {
        final outputFile = File(output);
        final outputSize = await outputFile.length();

        // Save to history
        final job = CompressionJob(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          createdAt: DateTime.now(),
          inputPath: _videoPath!,
          inputName: _videoName ?? 'video',
          inputSizeBytes: _videoSizeBytes,
          inputDurationMs: _videoDurationMs,
          outputPath: output,
          outputSizeBytes: outputSize,
          jobType: 'compress',
          status: 'done',
          preset: _selectedPreset,
        );
        await HistoryService().addJob(job);

        // Show interstitial
        AdService().showInterstitial();

        setState(() {
          _outputPath = output;
          _outputSize = outputSize;
          _isDone = true;
          _isProcessing = false;
        });
      } else {
        setState(() => _isProcessing = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Sıkıştırma başarısız oldu'),
              backgroundColor: Colors.red.shade800,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red.shade800,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<bool> _canProcess() async {
    if (PurchaseService().isPro) return true;
    final box = await Hive.openBox(AppConstants.settingsBox);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastDate = box.get('op_date', defaultValue: '');
    int count = lastDate == today ? box.get('op_count', defaultValue: 0) : 0;
    if (count >= AppConstants.freeOpsPerDay) return false;
    await box.put('op_date', today);
    await box.put('op_count', count + 1);
    return true;
  }

  void _showLimitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppTheme.border),
        ),
        title: const Text(
          'Günlük limit doldu',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Bugünkü 3 işlem hakkını kullandın. Pro\'ya geç (\$3.99) veya yarın tekrar dene.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Tamam',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/paywall');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentYellow,
              foregroundColor: Colors.black,
              minimumSize: const Size(100, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Pro\'ya Geç'),
          ),
        ],
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatDuration(int ms) {
    final seconds = ms ~/ 1000;
    final min = seconds ~/ 60;
    final sec = seconds % 60;
    return '$min:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sıkıştır'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: _isDone ? _buildResult() : _buildContent(),
          ),
          if (_isProcessing)
            CompressionProgress(
              progress: _progress,
              statusText: 'Sıkıştırılıyor...',
              remainingTime: _progress > 0
                  ? 'Tahmini ${((1 - _progress) * 30).round()} sn kaldı'
                  : null,
              onCancel: () async {
                await _ffmpegService.cancel();
                setState(() => _isProcessing = false);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_videoPath == null) {
      return Column(
        children: [
          const SizedBox(height: 40),
          VideoDropZone(
            onTap: _pickVideo,
            accentColor: AppTheme.accentOrange,
          ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
          const SizedBox(height: 24),
          Text(
            'Bir video seçerek başla',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary.withAlpha(150),
            ),
          ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Video preview
        _buildVideoPreview(),
        const SizedBox(height: 20),

        // Video info
        _buildVideoInfo(),
        const SizedBox(height: 24),

        // Quality selector label
        _buildLabel('KALİTE'),
        const SizedBox(height: 12),

        // Quality selector
        QualitySelector(
          selectedPreset: _selectedPreset,
          onChanged: (preset) => setState(() => _selectedPreset = preset),
        ),
        const SizedBox(height: 20),

        // Before/After bar
        _buildLabel('TAHMİNİ SONUÇ'),
        const SizedBox(height: 12),

        BeforeAfterBar(
          inputSize: _formatSize(_videoSizeBytes),
          estimatedSize: _formatSize(
            (_videoSizeBytes *
                    (1 -
                        (FfmpegService.presets[_selectedPreset]!['estimatedReduction']
                            as double)))
                .round(),
          ),
          estimatedReduction: FfmpegService
              .presets[_selectedPreset]!['estimatedReduction'] as double,
        ),
        const SizedBox(height: 32),

        // Compress button
        ElevatedButton(
          onPressed: _compress,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.compress_rounded, size: 20),
              SizedBox(width: 10),
              Text('Sıkıştır'),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Change video
        Center(
          child: TextButton(
            onPressed: _pickVideo,
            child: const Text(
              'Farklı video seç',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoPreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: _videoController?.value.aspectRatio ?? 16 / 9,
            child: _videoController != null && _videoController!.value.isInitialized
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_videoController!.value.isPlaying) {
                          _videoController!.pause();
                        } else {
                          _videoController!.play();
                        }
                      });
                    },
                    child: VideoPlayer(_videoController!),
                  )
                : Container(color: AppTheme.surface),
          ),
          // Play overlay
          Positioned.fill(
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _videoController != null &&
                        !_videoController!.value.isPlaying
                    ? 1.0
                    : 0.0,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(120),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildVideoInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Row(
        children: [
          _infoChip(Icons.straighten_rounded, _formatSize(_videoSizeBytes)),
          _infoDivider(),
          _infoChip(
              Icons.timer_outlined, _formatDuration(_videoDurationMs)),
          if (_videoWidth != null && _videoHeight != null) ...[
            _infoDivider(),
            _infoChip(Icons.aspect_ratio_rounded,
                '${_videoWidth}x$_videoHeight'),
          ],
        ],
      ),
    ).animate(delay: 100.ms).fadeIn(duration: 400.ms);
  }

  Widget _infoChip(IconData icon, String text) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: AppTheme.textTertiary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoDivider() {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: AppTheme.border,
    );
  }

  Widget _buildLabel(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: AppTheme.accentOrange,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppTheme.textSecondary.withAlpha(180),
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    return Column(
      children: [
        const SizedBox(height: 40),
        ResultCard(
          inputSize: _formatSize(_videoSizeBytes),
          outputSize: _formatSize(_outputSize ?? 0),
          compressionRatio:
              ((_videoSizeBytes - (_outputSize ?? 0)) / _videoSizeBytes * 100),
          outputPath: _outputPath ?? '',
        ),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: () {
            setState(() {
              _isDone = false;
              _videoPath = null;
              _outputPath = null;
              _outputSize = null;
              _videoController?.dispose();
              _videoController = null;
            });
          },
          child: const Text('Yeni Video'),
        ),
      ],
    );
  }
}
