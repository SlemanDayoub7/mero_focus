import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/nav/paper_nav_bar.dart';
import '../../../../core/widgets/nav/paper_nav_destination.dart';
import '../../../../core/widgets/nav/paper_nav_icons.dart';
import '../controllers/home_tab_provider.dart';

/// The shell's bottom bar: five destinations, the selected one pressed.
class HomeNavBar extends ConsumerWidget {
  const HomeNavBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(homeTabProvider);
    return PaperNavBar(
      selectedIndex: tab.index,
      onSelected: (index) =>
          ref.read(homeTabProvider.notifier).select(HomeTab.values[index]),
      destinations: <PaperNavDestination>[
        PaperNavDestination(
          mark: PaperNavMark.timer,
          label: context.l10n.pomodoro,
        ),
        PaperNavDestination(
          mark: PaperNavMark.tasks,
          label: context.l10n.tasks,
        ),
        PaperNavDestination(
          mark: PaperNavMark.reminders,
          label: context.l10n.reminders,
        ),
        PaperNavDestination(
          mark: PaperNavMark.reports,
          label: context.l10n.reports,
        ),
        PaperNavDestination(
          mark: PaperNavMark.settings,
          label: context.l10n.settings,
        ),
      ],
    );
  }
}
