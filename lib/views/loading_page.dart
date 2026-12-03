import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../models/i18n.dart';

// Keep this value in sync with the version in pubspec.yaml.
const String _appVersion = '1.0.0+1';

class LoadingPage extends StatelessWidget {
  const LoadingPage({
    super.key,
    required this.message,
    required this.hasError,
    required this.onRetry,
  });

  final String message;
  final bool hasError;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _brandCard(),
                    const SizedBox(height: 32),
                    if (hasError) _startupError() else _loadingStatus(),
                    const SizedBox(height: 28),
                    if (I18n.contains('loading.version'))
                      Text(
                        'loading.version'.trWith(
                          params: {'version': _appVersion},
                        ),
                        style: const TextStyle(
                          color: AppColors.gray75Color,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.8,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _brandCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border.all(color: AppColors.blackColor, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.blackColor,
            offset: Offset(7, 7),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.yellowColor,
              border: Border.all(color: AppColors.blackColor, width: 3),
            ),
            child: const _BeeLogoMark(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(
                    color: AppColors.blackColor,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.4,
                  ),
                  children: [
                    TextSpan(text: 'app.brand_prefix'.tr),
                    TextSpan(
                      text: 'app.brand_digit'.tr,
                      style: const TextStyle(color: AppColors.darkOrange),
                    ),
                    TextSpan(text: 'app.brand_suffix'.tr),
                  ],
                ),
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loadingStatus() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.lightBlue,
            border: Border.all(color: AppColors.blackColor, width: 2),
          ),
          child: I18n.contains('loading.starting_up')
              ? Text(
                  'loading.starting_up'.tr,
                  style: const TextStyle(
                    color: AppColors.blackColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 18),
        _progressBar(),
        const SizedBox(height: 18),
        if (I18n.contains(message))
          Text(
            message.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.gray75Color,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
      ],
    );
  }

  Widget _progressBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border.all(color: AppColors.blackColor, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.blackColor,
            offset: Offset(5, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: SizedBox(
        height: 16,
        child: LinearProgressIndicator(
          value: null,
          color: AppColors.primaryColor,
          backgroundColor: AppColors.gray25Color,
        ),
      ),
    );
  }

  Widget _startupError() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.lightRed,
            border: Border.all(color: AppColors.blackColor, width: 3),
            boxShadow: const [
              BoxShadow(
                color: AppColors.blackColor,
                offset: Offset(5, 5),
                blurRadius: 0,
              ),
            ],
          ),
          child: Text(
            'loading.setup_failed'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.blackColor,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Material(
          color: AppColors.transparentColor,
          child: InkWell(
            onTap: onRetry,
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.yellowColor,
                border: Border.all(color: AppColors.blackColor, width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.blackColor,
                    offset: Offset(5, 5),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Text(
                'common.try_again'.tr,
                style: TextStyle(
                  color: AppColors.blackColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BeeLogoMark extends StatelessWidget {
  const _BeeLogoMark();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(left: 7, top: 19, child: _wing()),
        Positioned(right: 7, top: 19, child: _wing()),
        Positioned(
          left: 22,
          top: 6,
          child: Transform.rotate(
            angle: -0.35,
            child: Container(width: 3, height: 14, color: AppColors.blackColor),
          ),
        ),
        Positioned(
          right: 22,
          top: 6,
          child: Transform.rotate(
            angle: 0.35,
            child: Container(width: 3, height: 14, color: AppColors.blackColor),
          ),
        ),
        Positioned(
          bottom: 5,
          child: Container(
            width: 32,
            height: 36,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.yellowColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.blackColor, width: 2),
            ),
            child: Column(
              children: [
                Expanded(child: Container(color: AppColors.blackColor)),
                Expanded(child: Container(color: AppColors.yellowColor)),
                Expanded(child: Container(color: AppColors.blackColor)),
                Expanded(child: Container(color: AppColors.yellowColor)),
                Expanded(child: Container(color: AppColors.blackColor)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _wing() {
    return Container(
      width: 23,
      height: 15,
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        border: Border.all(color: AppColors.blackColor, width: 2),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
