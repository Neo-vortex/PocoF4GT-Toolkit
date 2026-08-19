import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/root_access/root_access_bloc.dart';
import '../../../bloc/root_access/root_access_event.dart';
import '../../../bloc/root_access/root_access_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../shared/gradient_background.dart';

class RootGateScreen extends StatelessWidget {
  final RootAccessStatus status;

  const RootGateScreen({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final checking = status == RootAccessStatus.checking ||
        status == RootAccessStatus.unknown;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (checking ? AppColors.neonCyan : AppColors.neonRed)
                          .withValues(alpha: 0.12),
                      border: Border.all(
                        color:
                            (checking ? AppColors.neonCyan : AppColors.neonRed)
                                .withValues(alpha: 0.4),
                      ),
                    ),
                    child: Icon(
                      checking
                          ? Icons.security_rounded
                          : Icons.no_encryption_gmailerrorred_rounded,
                      size: 48,
                      color: checking ? AppColors.neonCyan : AppColors.neonRed,
                    ),
                  )
                      .animate(
                        onPlay: (c) => checking ? c.repeat(reverse: true) : null,
                      )
                      .scaleXY(
                        begin: 1,
                        end: checking ? 1.06 : 1,
                        duration: 900.ms,
                        curve: Curves.easeInOut,
                      ),
                  const SizedBox(height: 28),
                  Text(
                    checking ? 'Checking root access…' : 'Root access required',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 12),
                  Text(
                    checking
                        ? 'Asking for a superuser grant so the app can talk to your LED chip and trigger hardware.'
                        : 'This app needs root to control the LED chip and '
                            'read the trigger hardware directly. Grant it in '
                            'Magisk or KernelSU and try again.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
                  const SizedBox(height: 32),
                  if (!checking)
                    FilledButton.icon(
                      onPressed: () => context
                          .read<RootAccessBloc>()
                          .add(const RootAccessCheckRequested()),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Try again'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.neonCyan,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
