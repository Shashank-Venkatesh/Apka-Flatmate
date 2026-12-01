import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class NBCard extends StatelessWidget {
  const NBCard({
    super.key,
    required this.child,
    this.color = AppColors.white,
    this.shadow = AppColors.black,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final Color color;
  final Color shadow;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppColors.black, width: 3),
        boxShadow: [BoxShadow(color: shadow, offset: const Offset(5, 5))],
      ),
      child: child,
    );
  }
}

class NBButton extends StatelessWidget {
  const NBButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.yellow,
  });

  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: color,
        foregroundColor: AppColors.black,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AppColors.black, width: 3),
          borderRadius: BorderRadius.zero,
        ),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ).copyWith(shadowColor: const WidgetStatePropertyAll(AppColors.black)),
      child: Text(label),
    );
  }
}

class LifestyleTag extends StatelessWidget {
  const LifestyleTag(this.label, {super.key, this.color = AppColors.white});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppColors.black, width: 2),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
