import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/trigger_action.dart';
import '../../../data/repositories/app_list_repository.dart';
import 'app_picker_screen.dart';
import 'calibration_screen.dart';

const _systemActions = [
  TriggerActionType.lock,
  TriggerActionType.volumeUp,
  TriggerActionType.volumeDown,
  TriggerActionType.back,
  TriggerActionType.home,
  TriggerActionType.recents,
  TriggerActionType.screenshot,
];

/// Lets the user choose what a trigger slot does, chaining into whatever
/// follow-up screen that choice needs (calibration for a touch point, the
/// app picker for launching an app, the recorder for a macro). Pops with
/// the finished [TriggerAction] once one's picked, or null if cancelled.
class ActionPickerScreen extends StatelessWidget {
  final String title;
  final Color accent;

  /// Whether [TriggerActionType.hold] should be offered — only makes
  /// sense for Direct mode, since gesture slots are only classified after
  /// the button is released, so there's no way to hold through them.
  final bool allowHold;

  const ActionPickerScreen({
    super.key,
    required this.title,
    required this.accent,
    this.allowHold = false,
  });

  Future<void> _pickTouchPoint(BuildContext context, {required bool hold}) async {
    final pos = await Navigator.of(context).push<Offset>(
      MaterialPageRoute(
        builder: (_) => CalibrationScreen(
          title: title,
          accent: accent,
          initial: const Offset(950, 1000),
        ),
        fullscreenDialog: true,
      ),
    );
    if (pos == null || !context.mounted) return;
    Navigator.of(context).pop(
      hold ? TriggerAction.hold(pos.dx, pos.dy) : TriggerAction.tap(pos.dx, pos.dy),
    );
  }

  Future<void> _pickApp(BuildContext context) async {
    final app = await Navigator.of(context).push<InstalledApp>(
      MaterialPageRoute(builder: (_) => const AppPickerScreen()),
    );
    if (app == null || !context.mounted) return;
    Navigator.of(context).pop(TriggerAction.launchApp(app.packageName, app.label));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text('Set $title'),
        backgroundColor: context.colors.background,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _sectionLabel('Touch a spot on screen'),
          _tile(
            context,
            icon: Icons.touch_app_rounded,
            label: 'Tap once',
            subtitle: 'A single tap at a point you choose',
            onTap: () => _pickTouchPoint(context, hold: false),
          ),
          if (allowHold)
            _tile(
              context,
              icon: Icons.pan_tool_rounded,
              label: 'Hold while pressed',
              subtitle: 'Touch stays down for as long as you hold the trigger',
              onTap: () => _pickTouchPoint(context, hold: true),
            ),
          const Divider(height: 24),
          _sectionLabel('System'),
          for (final type in _systemActions)
            _tile(
              context,
              icon: TriggerAction.system(type).icon,
              label: TriggerAction.system(type).label,
              onTap: () => Navigator.of(context).pop(TriggerAction.system(type)),
            ),
          const Divider(height: 24),
          _sectionLabel('Apps'),
          _tile(
            context,
            icon: Icons.rocket_launch_rounded,
            label: 'Launch an app',
            subtitle: 'Pick from your installed apps',
            onTap: () => _pickApp(context),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
      );

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String label,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: accent),
      title: Text(label),
      subtitle: subtitle != null
          ? Text(subtitle,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12))
          : null,
      onTap: onTap,
    );
  }
}
