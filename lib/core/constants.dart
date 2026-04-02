class AppConstants {
  static const String appName = 'Squish';
  static const String appVersion = '1.0.0';
  
  // Hive box names
  static const String historyBox = 'compression_history';
  static const String settingsBox = 'settings';
  
  // Free tier limits
  static const int freeOpsPerDay = 3;
  
  // IAP
  static const String proProductId = 'squish_pro_lifetime';
  static const double proPrice = 3.99;
  
  // AdMob (test IDs — replace with real ones before release)
  static const String adBannerAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const String adBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static const String adInterstitialAndroid = 'ca-app-pub-3940256099942544/1033173712';
  static const String adInterstitialIos = 'ca-app-pub-3940256099942544/4411468910';
  
  // Supported formats
  static const List<String> supportedInputFormats = ['mp4', 'mov', 'avi', 'mkv', 'webm', '3gp'];
  static const List<String> convertTargetFormats = ['mp4', 'mov', 'mkv', 'gif'];
}
