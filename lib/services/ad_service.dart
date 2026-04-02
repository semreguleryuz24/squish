import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../core/constants.dart';
import 'purchase_service.dart';

class AdService {
  static final AdService _instance = AdService._();
  factory AdService() => _instance;
  AdService._();

  BannerAd? bannerAd;
  InterstitialAd? _interstitialAd;
  bool _isInitialized = false;

  String get _bannerAdUnitId => Platform.isAndroid
      ? AppConstants.adBannerAndroid
      : AppConstants.adBannerIos;

  String get _interstitialAdUnitId => Platform.isAndroid
      ? AppConstants.adInterstitialAndroid
      : AppConstants.adInterstitialIos;

  Future<void> initialize() async {
    if (_isInitialized) return;
    await MobileAds.instance.initialize();
    _isInitialized = true;
  }

  BannerAd createBannerAd() {
    bannerAd = BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          bannerAd = null;
        },
      ),
    );
    bannerAd!.load();
    return bannerAd!;
  }

  void loadInterstitial() {
    if (PurchaseService().isPro) return;
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  void showInterstitial() {
    if (PurchaseService().isPro) return;
    _interstitialAd?.show();
    _interstitialAd = null;
    loadInterstitial();
  }

  void dispose() {
    bannerAd?.dispose();
    _interstitialAd?.dispose();
  }
}
