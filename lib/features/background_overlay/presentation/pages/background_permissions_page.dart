import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/background_permissions_section.dart';

/// In-app explanation and consent flow for the two Android permissions that
/// make the background timer reliable (ADR-0009).
class BackgroundPermissionsPage extends StatelessWidget {
  const BackgroundPermissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppScaffold(
      appBar: AppAppBar(title: l10n.backgroundPermissions),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.md),
        child: BackgroundPermissionsSection(),
      ),
    );
  }
}
