import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/update_controller.dart';

export '../controllers/update_controller.dart'
    show UpdateController, UpdateState;
export 'update_repository_provider.dart' show updateRepositoryProvider;

/// Update check state shared by the startup prompt and the About page.
final updateControllerProvider =
    NotifierProvider<UpdateController, UpdateState>(UpdateController.new);
