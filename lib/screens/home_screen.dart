import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme.dart';
import '../core/router.dart';
import '../widgets/tool_card.dart';
import '../services/purchase_service.dart';
import '../services/history_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.only(
            top: statusBarHeight + 16,
            left: 20,
            right: 20,
            bottom: 40,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),
              const SizedBox(height: 40),

              // Hero title
              _buildHeroTitle(),
              const SizedBox(height: 12),

              // Subtitle
              _buildSubtitle(),
              const SizedBox(height: 36),

              // Stats bar
              _buildStatsBar(),
              const SizedBox(height: 28),

              // Section label
              _buildSectionLabel(),
              const SizedBox(height: 16),

              // Tool cards
              _buildToolCards(),

              const SizedBox(height: 32),

              // Pro banner (if not pro)
              if (!PurchaseService().isPro) _buildProBanner(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            // Logo
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppTheme.gradientOrange,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(11),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentOrange.withAlpha(50),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'S',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Squish',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        // History + Settings
        Row(
          children: [
            _iconButton(
              Icons.history_rounded,
              () => Navigator.pushNamed(context, AppRouter.history),
            ),
            const SizedBox(width: 8),
            if (!PurchaseService().isPro)
              _iconButton(
                Icons.workspace_premium_rounded,
                () => Navigator.pushNamed(context, AppRouter.paywall),
                color: AppTheme.accentYellow,
              ),
          ],
        ),
      ],
    )
        .animate()
        .fadeIn(duration: 500.ms)
        .slideY(begin: -0.1, curve: Curves.easeOutCubic);
  }

  Widget _iconButton(IconData icon, VoidCallback onTap,
      {Color color = AppTheme.textSecondary}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border, width: 0.5),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  Widget _buildHeroTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Videolarını',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w800,
            height: 1.1,
            letterSpacing: -1.5,
            color: AppTheme.textPrimary,
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: AppTheme.gradientOrange,
          ).createShader(bounds),
          child: const Text(
            'küçült.',
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              height: 1.1,
              letterSpacing: -1.5,
              color: Colors.white,
            ),
          ),
        ),
      ],
    )
        .animate(delay: 100.ms)
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.15, curve: Curves.easeOutCubic);
  }

  Widget _buildSubtitle() {
    return Text(
      'Sıkıştır, kırp ve dönüştür — hepsi cihazında.',
      style: TextStyle(
        fontSize: 15,
        color: AppTheme.textSecondary.withAlpha(200),
        height: 1.4,
        letterSpacing: -0.2,
      ),
    )
        .animate(delay: 200.ms)
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.15, curve: Curves.easeOutCubic);
  }

  Widget _buildStatsBar() {
    final savedBytes = HistoryService().totalSavedBytes;
    final totalJobs = HistoryService().getAllJobs().length;

    if (totalJobs == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Row(
        children: [
          Icon(
            Icons.trending_down_rounded,
            color: AppTheme.accentGreen,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            _formatSize(savedBytes),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.accentGreen,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'tasarruf edildi',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary.withAlpha(180),
            ),
          ),
          const Spacer(),
          Container(
            width: 1,
            height: 20,
            color: AppTheme.border,
          ),
          const SizedBox(width: 14),
          Text(
            '$totalJobs',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'işlem',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary.withAlpha(180),
            ),
          ),
        ],
      ),
    ).animate(delay: 250.ms).fadeIn(duration: 500.ms);
  }

  Widget _buildSectionLabel() {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: AppTheme.accentOrange,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'ARAÇLAR',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.textSecondary.withAlpha(180),
            letterSpacing: 1.5,
          ),
        ),
      ],
    ).animate(delay: 300.ms).fadeIn(duration: 500.ms);
  }

  Widget _buildToolCards() {
    final tools = [
      {
        'icon': Icons.compress_rounded,
        'title': 'Sıkıştır',
        'subtitle': 'Boyutu küçült, kaliteyi koru',
        'accentColor': AppTheme.accentOrange,
        'gradient': AppTheme.gradientOrange,
        'route': AppRouter.compress,
      },
      {
        'icon': Icons.content_cut_rounded,
        'title': 'Kırp',
        'subtitle': 'İstediğin kısmı al',
        'accentColor': AppTheme.accentBlue,
        'gradient': AppTheme.gradientBlue,
        'route': AppRouter.trim,
      },
      {
        'icon': Icons.swap_horiz_rounded,
        'title': 'Dönüştür',
        'subtitle': 'MP4, MOV, GIF ve daha fazlası',
        'accentColor': AppTheme.accentGreen,
        'gradient': AppTheme.gradientGreen,
        'route': AppRouter.convert,
      },
    ];

    return Column(
      children: tools.asMap().entries.map((entry) {
        final i = entry.key;
        final tool = entry.value;
        return Padding(
          padding: EdgeInsets.only(bottom: i < tools.length - 1 ? 12 : 0),
          child: ToolCard(
            icon: tool['icon'] as IconData,
            title: tool['title'] as String,
            subtitle: tool['subtitle'] as String,
            accentColor: tool['accentColor'] as Color,
            gradientColors: tool['gradient'] as List<Color>,
            onTap: () => Navigator.pushNamed(context, tool['route'] as String),
          )
              .animate(delay: (350 + i * 100).ms)
              .fadeIn(duration: 500.ms)
              .slideY(begin: 0.15, curve: Curves.easeOutCubic),
        );
      }).toList(),
    );
  }

  Widget _buildProBanner() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRouter.paywall),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.accentYellow.withAlpha(15),
              AppTheme.accentOrange.withAlpha(10),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppTheme.accentYellow.withAlpha(40),
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.accentYellow.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: AppTheme.accentYellow,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pro\'ya Geç',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Reklamsız · Sınırsız işlem · \$3.99',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary.withAlpha(180),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.accentYellow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Aç',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate(delay: 650.ms)
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.15, curve: Curves.easeOutCubic);
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}
