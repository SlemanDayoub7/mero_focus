import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/app_info_channel.dart';

/// Version and build number of the installed app, shared by the About card
/// and the licences page.
final appInfoProvider = FutureProvider<AppInfo?>((ref) {
  return const AppInfoChannel().load();
});
