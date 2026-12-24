import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/core.dart';

/// شاشة البداية (screen 7 في التصميم).
///
/// شعار التطبيق، واسمه، والسطر اللي تحته، وبعد ثانيتين
/// بتروح للشاشة الرئيسية.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppDurations.splash, _goHome);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: AppSpacing.splashTop),
              Image.asset(
                AppAssets.logo,
                width: AppSpacing.splashLogoWidth,
                height: AppSpacing.splashLogoHeight,
                fit: BoxFit.contain,
              ),
              SizedBox(height: AppSpacing.splashTitleTopGap),
              Text(
                'ChiperPix',
                style: AppTextStyles.splashTitle,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.splashTaglineTopGap),
              Text(
                'Encrypt . Protect . Share Safely',
                style: AppTextStyles.splashTagline,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.splashHiddenTopGap),
              Text(
                '6..6.6..9',
                style: AppTextStyles.splashHiddenText,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
