import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/trigger_action.dart';
import '../../../data/repositories/macro_repository.dart';

enum _RecordPhase { idle, recording, done }

/// Records a tap/swipe sequence by watching the real touchscreen with
/// root, so it can be replayed later. Returns the captured
/// `List<MacroEvent>` via `Navigator.pop`, or null if the user backs out.
class MacroRecordScreen extends StatefulWidget {
  const MacroRecordScreen({super.key});

  @override
  State<MacroRecordScreen> createState() => _MacroRecordScreenState();
}

class _MacroRecordScreenState extends State<MacroRecordScreen> {
  _RecordPhase _phase = _RecordPhase.idle;
  List<MacroEvent> _events = const [];
  String? _error;
  Timer? _ticker;
  int _elapsedS = 0;

  @override
  void dispose() {
    _ticker?.cancel();
    if (_phase == _RecordPhase.recording) {
      context.read<MacroRepository>().cancelRecording();
    }
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _phase = _RecordPhase.recording;
      _elapsedS = 0;
      _error = null;
    });
    final ok = await context.read<MacroRepository>().startRecording();
    if (!ok) {
      setState(() {
        _phase = _RecordPhase.idle;
        _error = 'Couldn\'t find a touchscreen device to record from.';
      });
      return;
    }
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedS++);
    });
  }

  Future<void> _stop() async {
    _ticker?.cancel();
    final events = await context.read<MacroRepository>().stopRecording();
    setState(() {
      _events = events;
      _phase = _RecordPhase.done;
    });
  }

  void _discard() {
    setState(() {
      _phase = _RecordPhase.idle;
      _events = const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: const Text('Record a macro'),
        backgroundColor: context.colors.background,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(child: _buildBody(context)),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (_phase) {
      case _RecordPhase.idle:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fiber_manual_record_rounded,
                size: 56, color: AppColors.textMuted),
            const SizedBox(height: 20),
            const Text(
              'Minimize this app, then do the taps or swipes you want '
              'this trigger to repeat. Come back and hit Stop when '
              'you\'re done.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 13)),
            ],
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _start,
              icon: const Icon(Icons.fiber_manual_record_rounded),
              label: const Text('Start recording'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.neonRed,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              ),
            ),
          ],
        );
      case _RecordPhase.recording:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fiber_manual_record_rounded,
                    size: 56, color: AppColors.neonRed)
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .fade(begin: 1, end: 0.3, duration: 600.ms),
            const SizedBox(height: 20),
            Text(
              'Recording · ${_elapsedS}s',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Switch to your game now and perform the sequence',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _stop,
              icon: const Icon(Icons.stop_rounded),
              label: const Text('Stop'),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              ),
            ),
          ],
        );
      case _RecordPhase.done:
        final durationMs = _events.isEmpty ? 0 : _events.last.tMs;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _events.isEmpty
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_rounded,
              size: 56,
              color: _events.isEmpty ? AppColors.textMuted : AppColors.neonGreen,
            ),
            const SizedBox(height: 20),
            Text(
              _events.isEmpty
                  ? 'Nothing was captured'
                  : '${_events.length} events over ${(durationMs / 1000).toStringAsFixed(1)}s',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _events.isEmpty
                  ? 'Try again and make sure you touch the screen while recording.'
                  : 'This will replay exactly what you just did.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(
                  onPressed: _discard,
                  child: const Text('Discard'),
                ),
                const SizedBox(width: 12),
                if (_events.isNotEmpty)
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(_events),
                    child: const Text('Save macro'),
                  ),
              ],
            ),
          ],
        );
    }
  }
}
