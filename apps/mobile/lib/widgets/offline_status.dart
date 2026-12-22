import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

import '../dependencies.dart';

class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({super.key, required this.state});

  final MyApplicationsReady state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final connected = state.isConnected;
    final foreground = connected ? theme.colorScheme.onSurface : theme.colorScheme.onErrorContainer;
    final reason = connectionReason(state.refreshFailure);
    final status = connectionStatus(
      connected: connected,
      refreshedAt: state.refreshedAt,
      now: context.read<AppDependencies>().clock.now(),
    );
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: connected ? theme.jobly.fill : theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              Icon(connected ? Icons.cloud_done_outlined : Icons.cloud_off_outlined, size: 20, color: foreground),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(status, style: theme.textTheme.bodyMedium?.copyWith(color: foreground)),
                    if (reason != null) Text(reason, style: theme.textTheme.bodySmall?.copyWith(color: foreground)),
                  ],
                ),
              ),
              if (!connected)
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: foreground),
                  onPressed: () => context.read<MyApplicationsBloc>().add(const MyApplicationsRetried()),
                  child: const Text('Pokušaj ponovo'),
                )
              else
                const SizedBox(width: 8, height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class PendingLabel extends StatelessWidget {
  const PendingLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.schedule_send_outlined, size: 16, color: color),
        const SizedBox(width: 4),
        Text(pendingLabel, style: theme.textTheme.labelMedium?.copyWith(color: color)),
      ],
    );
  }
}

class RejectionNotice extends StatelessWidget {
  const RejectionNotice({super.key, required this.rejection, this.jobTitle});

  final RejectedChange rejection;
  final String? jobTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onErrorContainer;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(refusedTitle, style: theme.textTheme.titleSmall?.copyWith(color: foreground)),
              const SizedBox(height: 2),
              if (jobTitle != null) Text(jobTitle!, style: theme.textTheme.bodySmall?.copyWith(color: foreground)),
              Text(
                rejectedWithdrawalMessage(rejection.reason),
                style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(foregroundColor: foreground),
                  onPressed: () =>
                      context.read<MyApplicationsBloc>().add(MyApplicationsRejectionAcknowledged(rejection.key)),
                  child: const Text('U redu'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
