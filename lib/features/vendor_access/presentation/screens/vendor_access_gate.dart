import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/widgets/arena_brand.dart';
import '../../../../shared/widgets/arena_labels.dart';
import '../../../../shared/widgets/arena_loading_view.dart';
import '../../../../shared/widgets/arena_notice_banner.dart';
import '../cubit/vendor_access_cubit.dart';
import '../vendor_access_strings.dart';

/// Gates vendor management UI behind [VendorAccessCubit] enrollment verification.
class VendorAccessGate extends StatelessWidget {
  const VendorAccessGate({
    required this.builder,
    this.blockedShellBuilder,
    super.key,
  });

  final Widget Function(BuildContext context, AccessAllowed allowed) builder;
  final Widget Function(BuildContext context, Widget child)?
  blockedShellBuilder;

  @override
  Widget build(BuildContext context) {
    Widget wrapBlocked(Widget child) =>
        blockedShellBuilder?.call(context, child) ?? child;

    return BlocBuilder<VendorAccessCubit, VendorAccessState>(
      builder: (context, state) {
        switch (state) {
          case AccessChecking():
            return wrapBlocked(const _VendorAccessCheckingView());
          case AccessNotEnrolled(:final uid):
            return wrapBlocked(
              VendorNotEnrolledScreen(
                uid: uid,
                onRetry: () =>
                    unawaited(context.read<VendorAccessCubit>().retry()),
              ),
            );
          case AccessError(:final message):
            return wrapBlocked(
              _VendorAccessErrorView(
                message: message,
                onRetry: () =>
                    unawaited(context.read<VendorAccessCubit>().retry()),
              ),
            );
          case AccessAllowed():
            return builder(context, state);
        }
      },
    );
  }
}

/// Displays the anonymous device [uid] for admin enrollment with copy and retry actions.
class VendorNotEnrolledScreen extends StatelessWidget {
  const VendorNotEnrolledScreen({
    required this.uid,
    required this.onRetry,
    this.isChecking = false,
    super.key,
  });

  final String uid;
  final VoidCallback? onRetry;
  final bool isChecking;

  Future<void> _copyDeviceId(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    await Clipboard.setData(ClipboardData(text: uid));
    if (!context.mounted || messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(VendorAccessStrings.deviceIdCopied)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return VendorAccessScaffold(
      children: <Widget>[
        Text(
          VendorAccessStrings.notEnrolledTitle,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Text(
          VendorAccessStrings.notEnrolledExplanation,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          key: const ValueKey<String>('vendor-access-device-id-card'),
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  VendorAccessStrings.deviceIdLabel,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  uid,
                  key: const ValueKey<String>('vendor-access-device-id'),
                  style: textTheme.titleMedium?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          key: const ValueKey<String>('vendor-access-copy-button'),
          onPressed: () => unawaited(_copyDeviceId(context)),
          child: const ArenaIconLabel(
            icon: Icons.copy_outlined,
            label: VendorAccessStrings.copyDeviceId,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const ValueKey<String>('vendor-access-retry-button'),
          onPressed: isChecking ? null : onRetry,
          child: isChecking
              ? const ArenaBusyButtonLabel(
                  label: VendorAccessStrings.retrying,
                  mainAxisAlignment: MainAxisAlignment.center,
                  textAlign: TextAlign.center,
                )
              : const ArenaIconLabel(
                  icon: Icons.refresh,
                  label: VendorAccessStrings.retry,
                ),
        ),
      ],
    );
  }
}

/// Shared ArenaPass Console scaffold used by vendor access gate screens.
class VendorAccessScaffold extends StatelessWidget {
  const VendorAccessScaffold({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const ArenaBrandAppBarTitle(
          title: VendorAccessStrings.screenTitle,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: <Widget>[
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VendorAccessCheckingView extends StatelessWidget {
  const _VendorAccessCheckingView();

  @override
  Widget build(BuildContext context) {
    return VendorAccessScaffold(
      children: <Widget>[
        Semantics(
          key: const ValueKey<String>('vendor-access-checking-panel'),
          liveRegion: true,
          container: true,
          child: const ArenaLoadingView(
            label: VendorAccessStrings.checkingMessage,
            indicatorKey: ValueKey<String>('vendor-access-checking-indicator'),
            padding: EdgeInsets.symmetric(vertical: 48),
          ),
        ),
      ],
    );
  }
}

class _VendorAccessErrorView extends StatelessWidget {
  const _VendorAccessErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return VendorAccessScaffold(
      children: <Widget>[
        Text(
          VendorAccessStrings.errorTitle,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        ArenaNoticeBanner(
          key: const ValueKey<String>('vendor-access-error-panel'),
          icon: Icons.error_outline,
          message: message,
          isError: true,
          liveRegion: true,
          emphasizeText: true,
          padding: const EdgeInsets.all(16),
        ),
        const SizedBox(height: 20),
        FilledButton(
          key: const ValueKey<String>('vendor-access-error-retry-button'),
          onPressed: onRetry,
          child: const ArenaIconLabel(
            icon: Icons.refresh,
            label: VendorAccessStrings.retry,
          ),
        ),
      ],
    );
  }
}
