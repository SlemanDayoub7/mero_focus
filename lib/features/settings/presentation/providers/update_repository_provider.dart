import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/update_manifest_client.dart';
import '../../domain/repositories/update_repository.dart';

/// Source of the latest published release; overridable in tests.
final updateRepositoryProvider = Provider<UpdateRepository>((ref) {
  return UpdateManifestClient();
});
