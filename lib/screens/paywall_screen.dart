import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme.dart';
import '../services/purchase_service.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Close button
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.border, width: 0.5),
                    ),
                    child: const Icon(Icons.close_rounded, size: 18, color: AppTheme.textSecondary),
                  ),
                ),
              ),
              const Spacer(flex: 2),
              // Crown icon
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppTheme.gradientYellow, begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: AppTheme.accentYellow.withAlpha(50), blurRadius: 24, offset: const Offset(0, 8))],
                ),
                child: const Icon(Icons.bolt_rounded, color: Colors.black, size: 40),
              ).animate().scale(begin: const Offset(0.8, 0.8), duration: 600.ms, curve: Curves.elasticOut).fadeIn(duration: 300.ms),
              const SizedBox(height: 32),
              // Title
              const Text('Bir kere öde.', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1))
                  .animate(delay: 100.ms).fadeIn(duration: 500.ms).slideY(begin: 0.15),
              ShaderMask(
                shaderCallback: (b) => const LinearGradient(colors: AppTheme.gradientYellow).createShader(b),
                child: const Text('Sonsuza kadar kullan.', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1, color: Colors.white)),
              ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideY(begin: 0.15),
              const SizedBox(height: 36),
              // Features
              ...[
                _feature(Icons.block_rounded, 'Reklamsız deneyim', 0),
                _feature(Icons.all_inclusive_rounded, 'Sınırsız işlem', 1),
                _feature(Icons.history_rounded, 'Tam geçmiş erişimi', 2),
              ],
              const SizedBox(height: 40),
              // Price
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('\$3.99', style: TextStyle(fontSize: 42, fontWeight: FontWeight.w800, color: AppTheme.accentYellow, letterSpacing: -1)),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Tek seferlik', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  Text('İade garantisi', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary.withAlpha(150))),
                ]),
              ]).animate(delay: 500.ms).fadeIn(duration: 500.ms),
              const Spacer(flex: 1),
              // Buy button
              ElevatedButton(
                onPressed: () async {
                  await PurchaseService().buyPro();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentYellow,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 58),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text('Satın Al', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ).animate(delay: 600.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1),
              const SizedBox(height: 14),
              // Restore
              TextButton(
                onPressed: () async {
                  await PurchaseService().restore();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: const Text('Satın alma geri yüklendi'), backgroundColor: AppTheme.surface, behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    );
                  }
                },
                child: Text('Satın almayı geri yükle', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary.withAlpha(150))),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String text, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppTheme.accentYellow.withAlpha(15), borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: AppTheme.accentYellow, size: 20),
          ),
          const SizedBox(width: 14),
          Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.2)),
        ],
      ),
    ).animate(delay: (300 + index * 80).ms).fadeIn(duration: 400.ms).slideX(begin: 0.1);
  }
}
