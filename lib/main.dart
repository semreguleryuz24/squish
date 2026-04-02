import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme.dart';
import 'core/router.dart';
import 'models/compression_job.dart';
import 'services/purchase_service.dart';
import 'services/ad_service.dart';
import 'services/history_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Status bar styling
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppTheme.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Hive
  await Hive.initFlutter();
  Hive.registerAdapter(CompressionJobAdapter());

  // Services
  await HistoryService().initialize();
  await PurchaseService().initialize();
  await AdService().initialize();
  AdService().loadInterstitial();

  runApp(const SquishApp());
}

class SquishApp extends StatelessWidget {
  const SquishApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Squish',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialRoute: AppRouter.home,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
