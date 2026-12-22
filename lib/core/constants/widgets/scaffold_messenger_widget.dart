import 'package:flutter/material.dart';
import 'package:productcart/core/config/colors.dart';

enum SnackBarType { success, error, warning, info }

class AppSnackBar {
  AppSnackBar._();

  static void show(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
    String? title,
  }) {
    final style = _getStyle(type);

    final messenger = ScaffoldMessenger.of(context);
    final textTheme = Theme.of(context).textTheme;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          duration: const Duration(seconds: 4),
          content: Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
            decoration: BoxDecoration(
              color: style.backgroundColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.18),
              ),
              boxShadow: [
                BoxShadow(
                  color: style.backgroundColor.withValues(alpha: 0.24),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    style.icon,
                    size: 21,
                    color: style.foregroundColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title ?? style.title,
                        style: textTheme.titleSmall?.copyWith(
                          color: style.foregroundColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        message,
                        style: textTheme.bodySmall?.copyWith(
                          color: style.foregroundColor.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Dismiss message',
                  onPressed: messenger.hideCurrentSnackBar,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 19,
                    color: style.foregroundColor.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }

  static _SnackBarStyle _getStyle(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return const _SnackBarStyle(
          title: 'Success',
          icon: Icons.check_circle_rounded,
          backgroundColor: AppColors.success,
          foregroundColor: AppColors.white,
        );

      case SnackBarType.error:
        return const _SnackBarStyle(
          title: 'Error',
          icon: Icons.error_rounded,
          backgroundColor: AppColors.error,
          foregroundColor: AppColors.white,
        );

      case SnackBarType.warning:
        return const _SnackBarStyle(
          title: 'Warning',
          icon: Icons.warning_amber_rounded,
          backgroundColor: AppColors.warning,
          foregroundColor: AppColors.white,
        );

      case SnackBarType.info:
        return const _SnackBarStyle(
          title: 'Information',
          icon: Icons.info_rounded,
          backgroundColor: AppColors.info,
          foregroundColor: AppColors.white,
        );
    }
  }
}

class _SnackBarStyle {
  const _SnackBarStyle({
    required this.title,
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
  });

  final String title;
  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;
}

class SnackBarTestPage extends StatelessWidget {
  const SnackBarTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'SnackBar Preview',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),

        const SizedBox(height: 16),

        _SnackBarTestButton(
          title: 'Show Success',
          icon: Icons.check_circle_outline_rounded,
          color: AppColors.success,
          onTap: () {
            AppSnackBar.show(
              context,
              type: SnackBarType.success,
              message: 'Profile updated successfully.',
            );
          },
        ),

        const SizedBox(height: 12),

        _SnackBarTestButton(
          title: 'Show Error',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
          onTap: () {
            AppSnackBar.show(
              context,
              type: SnackBarType.error,
              message: 'Something went wrong. Please try again.',
            );
          },
        ),

        const SizedBox(height: 12),

        _SnackBarTestButton(
          title: 'Show Warning',
          icon: Icons.warning_amber_rounded,
          color: AppColors.warning,
          onTap: () {
            AppSnackBar.show(
              context,
              type: SnackBarType.warning,
              message: 'Please complete all required fields.',
            );
          },
        ),

        const SizedBox(height: 12),

        _SnackBarTestButton(
          title: 'Show Information',
          icon: Icons.info_outline_rounded,
          color: AppColors.info,
          onTap: () {
            AppSnackBar.show(
              context,
              type: SnackBarType.info,
              message: 'Your changes will take effect shortly.',
            );
          },
        ),
      ],
    );
  }
}

class _SnackBarTestButton extends StatelessWidget {
  const _SnackBarTestButton({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19, color: color),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
