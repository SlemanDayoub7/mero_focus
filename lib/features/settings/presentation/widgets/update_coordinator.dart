import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/update_providers.dart';
import 'update_dialog.dart';

/// Checks for app updates after the first frame and whenever the app returns
/// to the foreground. The controller throttles automatic checks so this never
/// becomes a network loop.
class UpdateCoordinator extends ConsumerStatefulWidget {
  const UpdateCoordinator({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<UpdateCoordinator> createState() => _UpdateCoordinatorState();
}

class _UpdateCoordinatorState extends ConsumerState<UpdateCoordinator>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_checkForUpdates());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_checkForUpdates());
    }
  }

  Future<void> _checkForUpdates() async {
    if (!mounted) return;
    final controller = ref.read(updateControllerProvider.notifier);
    final fetched = await controller.check();
    if (!fetched || !mounted) return;

    final state = ref.read(updateControllerProvider);
    final latest = state.latest;
    if (!state.hasUpdate || latest == null) return;
    if (!state.isMandatory && controller.isDismissed(latest)) return;

    await showUpdateDialog(
      context,
      update: latest,
      mandatory: state.isMandatory,
      supportedAbis: state.supportedAbis,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
