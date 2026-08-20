import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../data/models/trigger_action.dart';
import '../../../../data/models/trigger_profile.dart';
import '../action_picker_screen.dart';

/// One physical shoulder trigger's full settings: enabled switch, a
/// Direct/Gestures mode toggle, and either one action (Direct) or three
/// — tap, long-press, double-press (Gestures) — each editable and
/// individually testable. The coloured edge stripe echoes the same
/// accent used for this side everywhere else (the phone diagram, the
/// nav) so "which physical button is this" never needs a second look.
class TriggerTargetCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final TriggerSideConfig config;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<TriggerSideMode> onModeChanged;
  final void Function(TriggerSlot slot, TriggerAction action) onActionChanged;
  final void Function(TriggerAction action, String testKey) onTest;

  /// Key of the row currently mid-test (`"$title:${slot.name}"`), or null.
  final String? activeTestKey;

  const TriggerTargetCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.config,
    required this.onEnabledChanged,
    required this.onModeChanged,
    required this.onActionChanged,
    required this.onTest,
    this.activeTestKey,
  });

  Future<void> _edit(BuildContext context, TriggerSlot slot) async {
    final action = await Navigator.of(context).push<TriggerAction>(
      MaterialPageRoute(
        builder: (_) => ActionPickerScreen(
          title: _slotLabel(slot),
          accent: color,
          allowHold: slot == TriggerSlot.direct,
        ),
        fullscreenDialog: true,
      ),
    );
    if (action != null) onActionChanged(slot, action);
  }

  String _slotLabel(TriggerSlot slot) {
    switch (slot) {
      case TriggerSlot.direct:
        return title;
      case TriggerSlot.tap:
        return '$title · Tap';
      case TriggerSlot.longPress:
        return '$title · Long-press';
      case TriggerSlot.doublePress:
        return '$title · Double-press';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Radii.lg),
      child: AnimatedContainer(
        duration: Motion.standard,
        curve: Motion.standardCurve,
        decoration: BoxDecoration(color: c.surfaceRaised),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedContainer(
                duration: Motion.standard,
                width: 4,
                color: config.enabled ? color : Colors.transparent,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      Spacing.lg, Spacing.xl, Spacing.xl, Spacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: color.withValues(
                                  alpha: config.enabled ? 0.16 : 0.08),
                              borderRadius: BorderRadius.circular(Radii.sm),
                            ),
                            child: Icon(
                              icon,
                              color: config.enabled ? color : c.textMuted,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: Spacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title,
                                    style:
                                        Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: 2),
                                Text(
                                  description,
                                  style: TextStyle(
                                      color: c.textMuted, fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                          Switch(value: config.enabled, onChanged: onEnabledChanged),
                        ],
                      ),
                      AnimatedSize(
                        duration: Motion.standard,
                        curve: Motion.standardCurve,
                        child: config.enabled
                            ? Column(
                                children: [
                                  const SizedBox(height: Spacing.lg),
                                  Divider(color: c.border),
                                  const SizedBox(height: Spacing.md),
                                  _ModeSwitch(
                                    mode: config.mode,
                                    color: color,
                                    onChanged: onModeChanged,
                                  ),
                                  const SizedBox(height: Spacing.md),
                                  if (config.mode == TriggerSideMode.direct)
                                    _ActionRow(
                                      label: 'Fires on press',
                                      action: config.direct,
                                      color: color,
                                      testing: activeTestKey == '$title:direct',
                                      onEdit: () =>
                                          _edit(context, TriggerSlot.direct),
                                      onTest: () =>
                                          onTest(config.direct, '$title:direct'),
                                    )
                                  else ...[
                                    _ActionRow(
                                      label: 'Tap',
                                      action: config.onTap,
                                      color: color,
                                      testing: activeTestKey == '$title:tap',
                                      onEdit: () =>
                                          _edit(context, TriggerSlot.tap),
                                      onTest: () =>
                                          onTest(config.onTap, '$title:tap'),
                                    ),
                                    const SizedBox(height: Spacing.sm),
                                    _ActionRow(
                                      label: 'Long-press',
                                      action: config.onLongPress,
                                      color: color,
                                      testing: activeTestKey == '$title:long',
                                      onEdit: () =>
                                          _edit(context, TriggerSlot.longPress),
                                      onTest: () => onTest(
                                          config.onLongPress, '$title:long'),
                                    ),
                                    const SizedBox(height: Spacing.sm),
                                    _ActionRow(
                                      label: 'Double-press',
                                      action: config.onDoublePress,
                                      color: color,
                                      testing: activeTestKey == '$title:double',
                                      onEdit: () => _edit(
                                          context, TriggerSlot.doublePress),
                                      onTest: () => onTest(
                                          config.onDoublePress, '$title:double'),
                                    ),
                                  ],
                                ],
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  final TriggerSideMode mode;
  final Color color;
  final ValueChanged<TriggerSideMode> onChanged;

  const _ModeSwitch({
    required this.mode,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _segment(
            context,
            'Direct',
            selected: mode == TriggerSideMode.direct,
            onTap: () => onChanged(TriggerSideMode.direct),
          ),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: _segment(
            context,
            'Gestures',
            selected: mode == TriggerSideMode.gestures,
            onTap: () => onChanged(TriggerSideMode.gestures),
          ),
        ),
      ],
    );
  }

  Widget _segment(BuildContext context, String label,
      {required bool selected, required VoidCallback onTap}) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.quick,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.16) : c.surfaceHighlight,
          borderRadius: BorderRadius.circular(Radii.sm - 2),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? color : c.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final String label;
  final TriggerAction action;
  final Color color;
  final bool testing;
  final VoidCallback onEdit;
  final VoidCallback onTest;

  const _ActionRow({
    required this.label,
    required this.action,
    required this.color,
    required this.testing,
    required this.onEdit,
    required this.onTest,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surfaceHighlight,
      borderRadius: BorderRadius.circular(Radii.md - 2),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(Radii.md - 2),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md, vertical: Spacing.sm),
          child: Row(
            children: [
              Icon(action.icon, size: 17, color: color),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: TextStyle(color: c.textMuted, fontSize: 11)),
                    Text(
                      action.label,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: testing || !action.isSet ? null : onTest,
                icon: testing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(Icons.play_arrow_rounded, color: color, size: 20),
                visualDensity: VisualDensity.compact,
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
