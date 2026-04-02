import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme.dart';
import '../services/history_service.dart';
import '../models/compression_job.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<CompressionJob> _jobs = [];

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  void _loadJobs() {
    setState(() => _jobs = HistoryService().getAllJobs());
  }

  Color _jobColor(String type) {
    switch (type) {
      case 'compress': return AppTheme.accentOrange;
      case 'trim': return AppTheme.accentBlue;
      case 'convert': return AppTheme.accentGreen;
      default: return AppTheme.accentOrange;
    }
  }

  IconData _jobIcon(String type) {
    switch (type) {
      case 'compress': return Icons.compress_rounded;
      case 'trim': return Icons.content_cut_rounded;
      case 'convert': return Icons.swap_horiz_rounded;
      default: return Icons.compress_rounded;
    }
  }



  String _fmtDate(DateTime d) {
    final now = DateTime.now();
    final diff = now.difference(d);
    if (diff.inMinutes < 1) return 'Az önce';
    if (diff.inHours < 1) return '${diff.inMinutes} dk önce';
    if (diff.inDays < 1) return '${diff.inHours} saat önce';
    if (diff.inDays < 7) return '${diff.inDays} gün önce';
    return '${d.day}.${d.month}.${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Geçmiş'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_jobs.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, size: 22, color: AppTheme.textSecondary),
              onPressed: () async {
                final confirm = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
                  backgroundColor: AppTheme.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppTheme.border)),
                  title: const Text('Tümünü sil?', style: TextStyle(fontWeight: FontWeight.w700)),
                  content: const Text('Tüm geçmiş silinecek.', style: TextStyle(color: AppTheme.textSecondary)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
                    ElevatedButton(onPressed: () => Navigator.pop(c, true),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
                      child: const Text('Sil'),
                    ),
                  ],
                ));
                if (confirm == true) { await HistoryService().clearAll(); _loadJobs(); }
              },
            ),
        ],
      ),
      body: _jobs.isEmpty ? _buildEmpty() : _buildList(),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88, height: 88,
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(24)),
            child: const Icon(Icons.history_rounded, size: 40, color: AppTheme.textTertiary),
          ),
          const SizedBox(height: 20),
          const Text('Henüz işlem yok', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Sıkıştırdığın videolar burada görünecek', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary.withAlpha(150))),
        ],
      ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: _jobs.length,
      itemBuilder: (context, index) {
        final job = _jobs[index];
        final color = _jobColor(job.jobType);
        return Dismissible(
          key: Key(job.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: Colors.red.shade900, borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.delete_rounded, color: Colors.white),
          ),
          onDismissed: (_) async {
            await HistoryService().deleteJob(job.id);
            _loadJobs();
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border, width: 0.5),
            ),
            child: GestureDetector(
              onTap: () {
                if (job.outputPath != null) {
                  Share.shareXFiles([XFile(job.outputPath!)]);
                }
              },
              child: Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: color.withAlpha(18), borderRadius: BorderRadius.circular(12)),
                  child: Icon(_jobIcon(job.jobType), color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(job.inputName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text(job.formattedInputSize, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    const Text(' → ', style: TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
                    Text(job.formattedOutputSize, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
                  ]),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  if (job.compressionRatio > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: color.withAlpha(15), borderRadius: BorderRadius.circular(6)),
                      child: Text('%${job.compressionRatio.round()}', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
                    ),
                  const SizedBox(height: 6),
                  Text(_fmtDate(job.createdAt), style: TextStyle(fontSize: 11, color: AppTheme.textSecondary.withAlpha(120))),
                ]),
              ]),
            ),
          ).animate(delay: (index * 60).ms).fadeIn(duration: 400.ms).slideX(begin: 0.05),
        );
      },
    );
  }
}
