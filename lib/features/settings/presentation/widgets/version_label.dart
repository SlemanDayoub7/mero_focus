import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/app_text.dart';
import '../providers/app_info_provider.dart';

/// The installed version and build number, with a neutral placeholder while
/// the platform channel answers.
class VersionLabel extends ConsumerWidget {
  const VersionLabel({super.key, this.variant = AppTextVariant.caption});

  final AppTextVariant variant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final appInfo = ref.watch(appInfoProvider);
    final info = appInfo.value;
    final text = info == null
        ? (appInfo.isLoading
              ? '${l10n.settingsVersionLabel} …'
              : '${l10n.settingsVersionLabel} —')
        : '${l10n.settingsVersionLabel} ${info.version} (${info.buildNumber})';
    return AppText(text, variant: variant);
  }
}
