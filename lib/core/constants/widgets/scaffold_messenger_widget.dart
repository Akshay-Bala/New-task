import 'package:flutter/material.dart';

enum SnackBarType { success, error, warning, info }

class AppSnackBar {
  AppSnackBar._();

  static void show(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
    String? title,
  }) {
    final _SnackBarStyle style = _getStyle(type);

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          duration: const Duration(seconds: 4),
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: style.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Icon(style.icon, size: 24, color: style.foregroundColor),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title ?? style.title,
                        style: AppTextStyles.inter14(
                          color: style.foregroundColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        message,
                        style: AppTextStyles.inter12(
                          color: style.foregroundColor,
                          fontWeight: FontWeight.w500,
                        ).copyWith(height: 1.35),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                InkWell(
                  onTap: messenger.hideCurrentSnackBar,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: style.foregroundColor,
                    ),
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
          backgroundColor: Color(0xFF176B3A),
          foregroundColor: Colors.white,
        );

      case SnackBarType.error:
        return const _SnackBarStyle(
          title: 'Error',
          icon: Icons.error_rounded,
          backgroundColor: Color(0xFFB42318),
          foregroundColor: Colors.white,
        );

      case SnackBarType.warning:
        return const _SnackBarStyle(
          title: 'Warning',
          icon: Icons.warning_amber_rounded,
          backgroundColor: Color(0xFF8A5700),
          foregroundColor: Colors.white,
        );

      case SnackBarType.info:
        return const _SnackBarStyle(
          title: 'Information',
          icon: Icons.info_rounded,
          backgroundColor: Color(0xFF175CD3),
          foregroundColor: Colors.white,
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
          style: AppTextStyles.inter18(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 16),

        _SnackBarTestButton(
          title: 'Show Success',
          icon: Icons.check_circle_outline_rounded,
          color: const Color(0xFF2E7D32),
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
          color: const Color(0xFFD32F2F),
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
          color: const Color(0xFFED8B00),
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
          color: const Color(0xFF1976D2),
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
      color: Colors.transparent,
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
                  style: AppTextStyles.inter12(
                    color: color,
                    fontWeight: FontWeight.w600,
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
