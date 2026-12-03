import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/theme/text_styles.dart';
import '../../models/i18n.dart';

class GamePageLayout extends StatelessWidget {
  const GamePageLayout({
    super.key,
    required this.status,
    required this.board,
    required this.onRestart,
    this.subtitle,
    this.footer,
  });

  final String status;
  final String? subtitle;
  final Widget board;
  final Widget? footer;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.transparent,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StatusPanel(status: status, subtitle: subtitle),
              if (footer != null) ...[const SizedBox(height: 14), footer!],
              const SizedBox(height: 20),
              GameBoardPanel(child: board),
              const SizedBox(height: 22),
              GameActionButton(
                label: 'common.restart'.tr,
                icon: Icons.refresh_rounded,
                onPressed: onRestart,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.status, this.subtitle});

  final String status;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    decoration: BoxDecoration(
      color: AppColors.backgroundColor,
      borderRadius: AppShapes.large,
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A635D53),
          offset: Offset(5, 5),
          blurRadius: 12,
        ),
        BoxShadow(
          color: Color(0xD9FFFFFF),
          offset: Offset(-5, -5),
          blurRadius: 12,
        ),
      ],
    ),
    child: Column(
      children: [
        Text(
          status,
          textAlign: TextAlign.center,
          style: AppTextStyles.content.copyWith(color: AppColors.gray75Color),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: AppTextStyles.mark.copyWith(color: AppColors.gray50Color),
          ),
        ],
      ],
    ),
  );
}

class GameBoardPanel extends StatelessWidget {
  const GameBoardPanel({super.key, required this.child, this.padding = 12});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: AppColors.backgroundColor,
      borderRadius: AppShapes.large,
      boxShadow: const [
        BoxShadow(
          color: Color(0x17635D53),
          offset: Offset(6, 6),
          blurRadius: 14,
        ),
        BoxShadow(
          color: Color(0xE6FFFFFF),
          offset: Offset(-6, -6),
          blurRadius: 14,
        ),
      ],
    ),
    child: child,
  );
}

class GameActionButton extends StatelessWidget {
  const GameActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onPressed,
      borderRadius: AppShapes.medium,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: AppShapes.medium,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A635D53),
              offset: Offset(4, 4),
              blurRadius: 9,
            ),
            BoxShadow(
              color: Color(0xD9FFFFFF),
              offset: Offset(-4, -4),
              blurRadius: 9,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: AppColors.primaryColor),
              const SizedBox(width: 9),
            ],
            Text(
              label,
              style: AppTextStyles.content.copyWith(
                color: AppColors.gray75Color,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
