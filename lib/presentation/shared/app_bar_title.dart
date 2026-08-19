import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// SliverAppBar's `title` only takes one widget, so this stacks a title
/// and a muted subtitle the same way every screen's header wants.
class AppBarTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const AppBarTitle({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
